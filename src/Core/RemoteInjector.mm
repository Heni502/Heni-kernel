#import "RemoteInjector.h"
#import "KernelBridge.h"
#import "Offsets.h"
#import <mach/mach.h>
#import <mach-o/getsect.h>
#import <mach-o/dyld.h>

extern "C" const struct mach_header_64 _mh_execute_header;

@implementation WLCInjector {
    NSTimer *_heartbeat;
    uint64_t _segAddr[4];
    uint64_t _segSize[4];
}

+ (instancetype)shared { static WLCInjector *i; static dispatch_once_t o; dispatch_once(&o, ^{ i = [WLCInjector new]; }); return i; }

static const uint8_t *segmentBytes(const char *name, size_t *outSize) {
    unsigned long sz = 0;
    const uint8_t *p = getsectiondata(&_mh_execute_header, "__TEXT", name, &sz);
    if (outSize) *outSize = (size_t)sz;
    return p;
}

- (BOOL)prepareWithTask:(mach_port_t)task pid:(pid_t)pid base:(uint64_t)base {
    _task = task; _pid = pid; _unityBase = base;
    vm_address_t addr = 0;
    kern_return_t kr = vm_allocate(task, &addr, (vm_size_t)REMOTE_ALLOC_SIZE,
                                   VM_FLAGS_ANYWHERE | VM_MAKE_TAG(VM_MEMORY_APPLICATION_SPECIFIC_1));
    if (kr != KERN_SUCCESS) {
        NSLog(@"[Inject] vm_allocate 失败 kr=%d", kr);
        return NO;
    }
    _remoteBase = (uint64_t)addr;
    vm_protect(task, addr, (vm_size_t)REMOTE_ALLOC_SIZE, FALSE,
               VM_PROT_READ | VM_PROT_WRITE | VM_PROT_EXECUTE);
    NSLog(@"[Inject] 远程块 0x%llx (0x%x)", _remoteBase, REMOTE_ALLOC_SIZE);
    return YES;
}

- (BOOL)writeRemote:(uint64_t)addr buf:(const void *)buf size:(size_t)size {
    kern_return_t kr = vm_write(_task, (vm_address_t)addr, (vm_offset_t)buf, (mach_msg_type_number_t)size);
    if (kr != KERN_SUCCESS) { NSLog(@"[Inject] write 0x%llx 失败 kr=%d", addr, kr); return NO; }
    return YES;
}

- (BOOL)readRemote:(uint64_t)addr buf:(void *)buf size:(size_t)size {
    vm_size_t got = 0;
    return vm_read_overwrite(_task, (vm_address_t)addr, (vm_size_t)size, (vm_address_t)buf, &got) == KERN_SUCCESS && got == (vm_size_t)size;
}

- (BOOL)fillSlots:(WLCRemoteSegment)seg {
    uint8_t slots[0x80] = {0};
    uint64_t *p = (uint64_t *)slots;
    p[1] = 0;
    p[2] = _unityBase + 0x2f1a00;
    p[3] = _unityBase + 0x2f1b40;
    p[4] = _unityBase + 0x2e9800;
    p[5] = _unityBase + 0x9c12a0;
    p[6] = [self localPlayer];
    p[7] = [self playerTable];
    uint32_t *q = (uint32_t *)(slots + 0x40);
    q[0] = 0x3f400000;
    q[1] = 0x3e800000;
    q[2] = 0x42480000;
    q[3] = 0x1;
    q[4] = 120;
    q[5] = (seg == WLCRemoteGhost) ? 0x47484f30 :
           (seg == WLCRemoteSilent) ? 0x534c5430 : 0x504c5930;
    return [self writeRemote:_remoteBase + SLOTS_OFFSET buf:slots size:sizeof(slots)];
}

- (uint64_t)localPlayer { return [WLKKernel shared].ready ? [[WLKKernel shared] kread64:_unityBase + 0x910000] : 0; }
- (uint64_t)playerTable { return [WLKKernel shared].ready ? [[WLKKernel shared] kread64:_unityBase + 0x910058] : 0; }

- (const char *)sectionNameFor:(WLCRemoteSegment)seg {
    switch (seg) {
        case WLCRemoteAutofire:    return "__autofire";
        case WLCRemoteGhost:       return "__ghost";
        case WLCRemotePlayerModes: return "__playermodes";
        case WLCRemoteSilent:      return "__silent";
    }
    return "__ghost";
}

- (BOOL)installSegment:(WLCRemoteSegment)seg params:(NSData *)params {
    size_t sz = 0;
    const uint8_t *bytes = segmentBytes([self sectionNameFor:seg], &sz);
    if (!bytes || sz < 0x40) { NSLog(@"[Inject] 段 %s 缺失", [self sectionNameFor:seg]); return NO; }

    uint64_t dst = _remoteBase + (uint64_t)seg * REMOTE_ALLOC_SIZE;
    if (dst + REMOTE_ALLOC_SIZE > _remoteBase + REMOTE_ALLOC_SIZE * 4) return NO;

    task_suspend(_task);
    BOOL ok = [self writeRemote:dst buf:bytes size:0x4000];
    if (ok && params.length) ok = [self writeRemote:dst + 0x4000 buf:params.bytes size:params.length];
    task_resume(_task);
    if (!ok) return NO;

    _segAddr[seg] = dst;
    _segSize[seg] = sz;
    vm_protect(_task, (vm_address_t)dst, 0x4000, FALSE, VM_PROT_READ | VM_PROT_EXECUTE);
    NSLog(@"[Inject] %s -> 0x%llx (%zu bytes)", [self sectionNameFor:seg], dst, sz);
    return [self verifySegment:seg];
}

- (BOOL)installAll {
    for (int i = 0; i < 4; i++) {
        if (![self installSegment:(WLCRemoteSegment)i params:nil]) return NO;
    }
    _installed = YES;
    return YES;
}

- (BOOL)verifySegment:(WLCRemoteSegment)seg {
    if (!_segAddr[seg]) return NO;
    uint8_t local[0x4000], remote[0x4000];
    size_t sz = 0;
    const uint8_t *bytes = segmentBytes([self sectionNameFor:seg], &sz);
    if (!bytes) return NO;
    memcpy(local, bytes, 0x4000);
    if (![self readRemote:_segAddr[seg] buf:remote size:0x4000]) return NO;
    return memcmp(local, remote, 0x4000) == 0;
}

- (void)startHeartbeat:(NSTimeInterval)interval {
    [_heartbeat invalidate];
    _heartbeat = [NSTimer scheduledTimerWithTimeInterval:interval repeats:YES block:^(NSTimer *t) {
        for (int i = 0; i < 4; i++) {
            if (![self verifySegment:(WLCRemoteSegment)i]) {
                NSLog(@"[Inject] 段 %d 被还原，重装", i);
                [self installSegment:(WLCRemoteSegment)i params:nil];
            }
        }
    }];
}

- (void)stopHeartbeat { [_heartbeat invalidate]; _heartbeat = nil; }

- (void)teardown {
    [self stopHeartbeat];
    if (_remoteBase && _task) {
        vm_deallocate(_task, (vm_address_t)_remoteBase, (vm_size_t)(REMOTE_ALLOC_SIZE * 4));
        _remoteBase = 0;
        _installed = NO;
    }
}
@end

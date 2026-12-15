#import "KernelBridge.h"
#import <dlfcn.h>
#import <mach/mach.h>

// libjailbreak 导出（运行时 dlsym，rootless/roothide/rootful 通用）
typedef int  (*jbd_init_t)(void);
typedef uint64_t (*proc_find_t)(const char *);
typedef uint32_t (*proc_task_t)(uint64_t);
typedef uint64_t (*kread64_t)(uint64_t);
typedef uint64_t (*kread_ptr_t)(uint64_t);
typedef int  (*vreadbuf_t)(uint64_t, void *, size_t);
typedef int  (*vwritebuf_t)(uint64_t, const void *, size_t);

@implementation WLKKernel {
    jbd_init_t    _init;
    proc_find_t   _procFind;
    proc_task_t   _procTask;
    kread64_t     _kread64;
    kread_ptr_t   _kreadPtr;
    vreadbuf_t    _vread;
    vwritebuf_t   _vwrite;
}
+ (instancetype)shared { static WLKKernel *k; static dispatch_once_t o; dispatch_once(&o, ^{ k = [WLKKernel new]; }); return k; }

static const char *kProviders[] = {
    "/var/jb/usr/lib/libjailbreak.dylib",
    "/var/jb/basebin/libjailbreak.dylib",
    "/var/jb/usr/lib/libjailbreak.roothide.dylib",
    "/usr/lib/libjailbreak.dylib",
    "/.jbroot/usr/lib/libjailbreak.dylib",
    NULL
};

- (BOOL)attach {
    if (_ready) return YES;
    // rootless 前缀由 libroot 提供，先试短路径再由 dyld 解析
    for (int i = 0; kProviders[i]; i++) {
        void *h = dlopen(kProviders[i], RTLD_NOW);
        if (!h) continue;
        _init     = (jbd_init_t)dlsym(h, "jbdInitPPLRW");
        _procFind = (proc_find_t)dlsym(h, "proc_find");
        _procTask = (proc_task_t)dlsym(h, "proc_task");
        _kread64  = (kread64_t)dlsym(h, "kread64");
        _kreadPtr = (kread_ptr_t)dlsym(h, "kread_ptr");
        _vread    = (vreadbuf_t)dlsym(h, "vreadbuf");
        _vwrite   = (vwritebuf_t)dlsym(h, "vwritebuf");
        if (!_vread || !_vwrite) { dlclose(h); continue; }
        if (_init && _init() != 0) { dlclose(h); continue; }
        _provider = [NSString stringWithUTF8String:kProviders[i]];
        _ready = YES;
        NSLog(@"[Kernel] Loaded provider %@", _provider);
        return YES;
    }
    NSLog(@"[Kernel] libjailbreak 未就绪，退化为 mach_vm 只读模式");
    return NO;
}
- (uint64_t)kread64:(uint64_t)a { return _kread64 ? _kread64(a) : (_kreadPtr ? _kreadPtr(a) : 0); }
- (uint32_t)kread32:(uint64_t)a { uint32_t v = 0; [self kread:a buf:&v len:4]; return v; }
- (BOOL)kread:(uint64_t)a buf:(void *)b len:(size_t)n { return _vread && _vread(a, b, n) == 0; }
- (BOOL)kwrite:(uint64_t)a buf:(const void *)b len:(size_t)n { return _vwrite && _vwrite(a, b, n) == 0; }
- (uint64_t)procFind:(NSString *)n { return _procFind ? _procFind(n.UTF8String) : 0; }
- (uint32_t)procTask:(uint64_t)p { return _procTask ? _procTask(p) : 0; }
@end

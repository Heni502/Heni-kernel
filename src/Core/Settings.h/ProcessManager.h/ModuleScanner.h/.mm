#import "ModuleScanner.h"
#import <mach/mach.h>
#import <mach-o/loader.h>

@implementation WLCScanner
+ (instancetype)shared { static WLCScanner *s; static dispatch_once_t o; dispatch_once(&o, ^{ s = [WLCScanner new]; }); return s; }

// 找到 __TEXT 段并返回 (基址, slide)
static BOOL parseImage(mach_port_t task, uint64_t addr, uint64_t *outBase, NSString **outName) {
    struct mach_header_64 hdr = {0};
    mach_vm_size_t got = 0;
    if (mach_vm_read_overwrite(task, addr, sizeof(hdr), (mach_vm_address_t)&hdr, &got) != KERN_SUCCESS) return NO;
    if (hdr.magic != MH_MAGIC_64 || got != sizeof(hdr)) return NO;

    uint8_t *cmds = calloc(1, hdr.sizeofcmds);
    if (!cmds) return NO;
    if (mach_vm_read_overwrite(task, addr + sizeof(hdr), hdr.sizeofcmds,
                               (mach_vm_address_t)cmds, &got) != KERN_SUCCESS) { free(cmds); return NO; }

    uint64_t textVM = 0;
    NSString *name = nil;
    uint8_t *p = cmds;
    for (uint32_t i = 0; i < hdr.ncmds && p < cmds + hdr.sizeofcmds; i++) {
        struct load_command *lc = (struct load_command *)p;
        if (lc->cmd == LC_SEGMENT_64) {
            struct segment_command_64 *sg = (struct segment_command_64 *)p;
            if (!strncmp(sg->segname, "__TEXT", 16)) textVM = sg->vmaddr;
        } else if (lc->cmd == LC_ID_DYLIB) {
            struct dylib_command *dl = (struct dylib_command *)p;
            const char *n = (const char *)p + dl->dylib.name.offset;
            name = [NSString stringWithUTF8String:n];
        } else if (lc->cmd == LC_LOAD_DYLIB) {
            struct dylib_command *dl = (struct dylib_command *)p;
            const char *n = (const char *)p + dl->dylib.name.offset;
            if (strstr(n, "UnityFramework")) name = [NSString stringWithUTF8String:n];
        }
        p += lc->cmdsize;
    }
    free(cmds);
    if (!name) return NO;
    // slide = 实际加载地址 - __TEXT vmaddr
    *outBase = (textVM ? addr - (textVM & 0xFFFFFFFFFFFFF000ULL) : addr);
    if (outName) *outName = name;
    return YES;
}

- (uint64_t)unityBaseInTask:(mach_port_t)task uuid:(NSString *)uuid {
    mach_vm_address_t addr = 0;
    mach_vm_size_t size = 0;
    natural_t depth = 0;
    while (1) {
        struct vm_region_submap_info_64 info;
        mach_msg_type_number_t count = VM_REGION_SUBMAP_INFO_COUNT_64;
        kern_return_t kr = mach_vm_region_recurse(task, &addr, &size, &depth,
                                                 (vm_region_recurse_info_t)&info, &count);
        if (kr != KERN_SUCCESS) break;
        if (!info.is_submap) {
            uint64_t base = 0; NSString *name = nil;
            if (parseImage(task, addr, &base, &name) &&
                ([name containsString:@"UnityFramework"] || [name containsString:@"garena"])) {
                NSLog(@"[Kernel] %@ matched at 0x%llx", name, base);
                if (uuid.length) NSLog(@"[Kernel] Unity UUID %@", uuid);
                return base;
            }
        }
        addr += size;
    }
    return 0;
}
@end

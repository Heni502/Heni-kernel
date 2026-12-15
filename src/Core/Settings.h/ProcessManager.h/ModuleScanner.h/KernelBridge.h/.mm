#import <Foundation/Foundation.h>

// libjailbreak 动态封装：rootless / roothide / rootful 全路径
@interface WLKKernel : NSObject
+ (instancetype)shared;
@property (nonatomic, readonly) BOOL ready;
@property (nonatomic, readonly) NSString *provider;   // libjailbreak 路径 / mach fallback
@property (nonatomic, assign) uint64_t unityBaseHint;      // 由 ModuleScanner 回填，供 ESP 使用
- (BOOL)attach;                                        // 初始化 PPLRW
- (uint64_t)kread64:(uint64_t)addr;
- (uint32_t)kread32:(uint64_t)addr;
- (BOOL)kread:(uint64_t)addr buf:(void *)buf len:(size_t)len;
- (BOOL)kwrite:(uint64_t)addr buf:(const void *)buf len:(size_t)len;
- (uint64_t)procFind:(NSString *)name;                 // proc_find
- (uint32_t)procTask:(uint64_t)proc;
@end

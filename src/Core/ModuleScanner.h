#import <Foundation/Foundation.h>

@interface WLCScanner : NSObject
+ (instancetype)shared;
// 在目标进程枚举映像，按 UnityFramework 特征与 UUID 匹配，返回 slide 后的基址
- (uint64_t)unityBaseInTask:(mach_port_t)task uuid:(NSString *)uuid;
@end

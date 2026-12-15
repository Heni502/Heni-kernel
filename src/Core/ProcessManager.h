#import <Foundation/Foundation.h>

@interface WLCProcess : NSObject
+ (instancetype)shared;
- (pid_t)findPID:(NSString *)bundleID;
- (BOOL)launch:(NSString *)bundleID;                  // posix_spawn + persona
- (mach_port_t)taskFor:(pid_t)pid;
- (BOOL)kill:(pid_t)pid;
@end

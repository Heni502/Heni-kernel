#import <Foundation/Foundation.h>

// 与样本 NSUserDefaults 键完全一致
extern NSString *const kAimEnabled, *const kESPEnabled, *const kSilentAim, *const kAutoFire;
extern NSString *const kGhostMode, *const kFakeLag, *const kRunSpeed, *const kFlyHeight;
extern NSString *const kFovSize, *const kAimSpeed, *const kESPMaxDistance, *const kSilentMaxDistance;
extern NSString *const kBoxColor, *const kFovColor, *const kLineColor, *const kSkeletonColor;

@interface WLCSettings : NSObject
+ (instancetype)shared;
- (BOOL)flag:(NSString *)key fallback:(BOOL)fb;
- (float)num:(NSString *)key fallback:(float)fb;
- (NSInteger)integer:(NSString *)key fallback:(NSInteger)fb;
- (void)setFlag:(BOOL)v forKey:(NSString *)key;
- (void)setNum:(float)v forKey:(NSString *)key;
- (void)reset;
@end

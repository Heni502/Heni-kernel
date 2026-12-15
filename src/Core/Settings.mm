#import "Settings.h"

NSString *const kAimEnabled = @"AimEnabled";
NSString *const kESPEnabled = @"ESPEnabled";
NSString *const kSilentAim  = @"SilentAim";
NSString *const kAutoFire   = @"AutoFire";
NSString *const kGhostMode  = @"GhostMode";
NSString *const kFakeLag    = @"FakeLag";
NSString *const kRunSpeed   = @"RunSpeed";
NSString *const kFlyHeight  = @"FlyHeight";
NSString *const kFovSize    = @"FovSize";
NSString *const kAimSpeed   = @"AimSpeed";
NSString *const kESPMaxDistance   = @"ESPMaxDistance";
NSString *const kSilentMaxDistance = @"SilentMaxDistance";
NSString *const kBoxColor   = @"BoxColor";
NSString *const kFovColor   = @"FovColor";
NSString *const kLineColor  = @"LineColor";
NSString *const kSkeletonColor = @"SkeletonColor";

@implementation WLCSettings
+ (instancetype)shared {
    static WLCSettings *s; static dispatch_once_t once;
    dispatch_once(&once, ^{ s = [WLCSettings new]; });
    return s;
}
- (NSUserDefaults *)d { return [NSUserDefaults standardUserDefaults]; }
- (BOOL)flag:(NSString *)key fallback:(BOOL)fb {
    id v = [[self d] objectForKey:key];
    return v ? [[self d] boolForKey:key] : fb;
}
- (float)num:(NSString *)key fallback:(float)fb {
    id v = [[self d] objectForKey:key];
    return v ? [[self d] floatForKey:key] : fb;
}
- (NSInteger)integer:(NSString *)key fallback:(NSInteger)fb {
    id v = [[self d] objectForKey:key];
    return v ? [[self d] integerForKey:key] : fb;
}
- (void)setFlag:(BOOL)v forKey:(NSString *)key { [[self d] setBool:v forKey:key]; [[self d] synchronize]; }
- (void)setNum:(float)v forKey:(NSString *)key  { [[self d] setFloat:v forKey:key]; [[self d] synchronize]; }
- (void)reset {
    NSDictionary *d = [[self d] dictionaryRepresentation];
    for (NSString *k in d) if ([k hasPrefix:@"Aim"] || [k hasPrefix:@"ESP"] ||
        [k hasSuffix:@"Floating"] || [@[@"SilentAim",@"AutoFire",@"GhostMode",@"FakeLag",
        @"RunSpeed",@"FlyHeight",@"FovSize",@"AimSpeed",@"FastFire",@"ShootNoReload",
        @"VisualSpin",@"Skeleton",@"XYZAxes",@"HeadRedDot",@"Health"] containsObject:k])
        [[self d] removeObjectForKey:k];
    [[self d] synchronize];
}
@end

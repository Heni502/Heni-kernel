#import <UIKit/UIKit.h>

// 悬浮快捷开关（对应样本 FloatingFeatureControl）
@interface WLCToggleButton : UIView
@property (nonatomic, copy) NSString *featureKey;
@property (nonatomic, copy) void (^onToggle)(BOOL on);
- (instancetype)initWithKey:(NSString *)key title:(NSString *)title symbol:(NSString *)symbol;
- (void)setFeatureActive:(BOOL)active;
@end

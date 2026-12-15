#import <UIKit/UIKit.h>

@class WLCSettings;

@interface WLCESP : NSObject
+ (instancetype)shared;
- (void)attachToView:(UIView *)host;
- (void)start;
- (void)stop;
@property (nonatomic, assign) BOOL espEnabled;
@end

#import <UIKit/UIKit.h>

@interface HUDMainWindow : UIWindow
@property (nonatomic, assign) BOOL passThroughExcept3Fingers;
@property (nonatomic, assign) NSInteger currentOrientation;
- (void)forceRotateToOrientation:(NSInteger)orientation;
@end

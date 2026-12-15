#import <UIKit/UIKit.h>
#import "HUDMainWindow.h"
#import "ModMenuController.h"
#import "HUDMainApplication.h"

@implementation HUDMainApplication
@end

@interface HUDMainApplicationDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) HUDMainWindow *window;
@end

@implementation HUDMainApplicationDelegate

- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    self.window = [[HUDMainWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    UIViewController *root = [UIViewController new];
    root.view.backgroundColor = [UIColor colorWithWhite:0.06 alpha:1];
    ModMenuController *menu = [ModMenuController new];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:menu];
    nav.navigationBar.barStyle = UIBarStyleBlack;
    root.view.backgroundColor = UIColor.clearColor;

    UIViewController *host = [UIViewController new];
    [host addChildViewController:nav];
    [host.view addSubview:nav.view];
    nav.view.frame = host.view.bounds;
    nav.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

    self.window.rootViewController = host;
    [self.window makeKeyAndVisible];
    return YES;
}
@end

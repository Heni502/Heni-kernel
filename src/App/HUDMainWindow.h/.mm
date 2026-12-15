#import "HUDMainWindow.h"

// 覆盖在游戏之上的系统级辅助窗口（私有 API 路径与样本一致）
extern "C" void SBSAccessibilityWindowHostingRegister(void);
extern "C" void GSEventInitialize(int a, int b);

@implementation HUDMainWindow

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.windowLevel = UIWindowLevelAlert + 100;
        self.backgroundColor = UIColor.clearColor;
        self.opaque = NO;
        self.rootViewController = [UIViewController new];
        self.rootViewController.view.backgroundColor = UIColor.clearColor;
    }
    return self;
}

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    if (!self.passThroughExcept3Fingers) return [super pointInside:point withEvent:event];
    // 三指以上才吃触摸，单指/双指穿透给游戏
    return event.allTouches.count >= 3;
}

- (void)forceRotateToOrientation:(NSInteger)orientation {
    _currentOrientation = orientation;
    if (@available(iOS 16.0, *)) {
        [self.rootViewController setNeedsUpdateOfSupportedInterfaceOrientations];
    }
    [self layoutSubviews];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    // 跟随游戏方向：调用方通过 FBSOrientationObserver 更新
    self.bounds = UIScreen.mainScreen.bounds;
}
@end

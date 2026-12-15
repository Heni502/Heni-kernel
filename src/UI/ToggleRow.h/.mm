#import "ToggleRow.h"
#import "Settings.h"

@implementation WLCToggleButton {
    UIImageView *_icon;
    UILabel *_caption;
    UIView *_glass;
    BOOL _on;
    CGPoint _dragCenter, _dragPoint;
    BOOL _moved;
}

- (instancetype)initWithKey:(NSString *)key title:(NSString *)title symbol:(NSString *)symbol {
    if ((self = [super initWithFrame:CGRectMake(0, 0, 64, 64)])) {
        _featureKey = [key copy];
        self.backgroundColor = UIColor.clearColor;

        _glass = [[UIView alloc] initWithFrame:self.bounds];
        _glass.backgroundColor = [UIColor colorWithWhite:0.1 alpha:0.55];
        _glass.layer.cornerRadius = 16;
        _glass.layer.borderWidth = 1;
        _glass.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.15].CGColor;
        [self addSubview:_glass];

        _icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
        _icon.tintColor = UIColor.whiteColor;
        _icon.frame = CGRectMake(20, 12, 24, 24);
        [self addSubview:_icon];

        _caption = [[UILabel alloc] initWithFrame:CGRectMake(0, 40, 64, 14)];
        _caption.text = title;
        _caption.textAlignment = NSTextAlignmentCenter;
        _caption.font = [UIFont systemFontOfSize:9 weight:UIFontWeightMedium];
        _caption.textColor = [UIColor colorWithWhite:0.9 alpha:1];
        [self addSubview:_caption];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handlePan:)];
        [self addGestureRecognizer:pan];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTap)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)handleTap {
    _on = !_on;
    [self setFeatureActive:_on];
    if (self.onToggle) self.onToggle(_on);
}

- (void)handlePan:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:self.superview];
    if (g.state == UIGestureRecognizerStateBegan) _moved = NO;
    if (g.state == UIGestureRecognizerStateChanged) {
        self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
        [g setTranslation:CGPointZero inView:self.superview];
        _moved = YES;
    }
    if (g.state == UIGestureRecognizerStateEnded && _moved) {
        [[NSUserDefaults standardUserDefaults] setFloat:self.center.x forKey:@"FloatingMenuBtnX"];
        [[NSUserDefaults standardUserDefaults] setFloat:self.center.y forKey:@"FloatingMenuBtnY"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
}

- (void)setFeatureActive:(BOOL)active {
    _on = active;
    _icon.tintColor = active ? [UIColor colorWithRed:0.2 green:0.85 blue:0.55 alpha:1] : UIColor.whiteColor;
    _glass.backgroundColor = active ? [UIColor colorWithRed:0.1 green:0.35 blue:0.25 alpha:0.6]
                                    : [UIColor colorWithWhite:0.1 alpha:0.55];
}
@end

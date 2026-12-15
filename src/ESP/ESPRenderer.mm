#import "ESPRenderer.h"
#import "Math3D.h"
#import "KernelBridge.h"
#import "Offsets.h"
#import "Settings.h"
#import <QuartzCore/QuartzCore.h>

@interface WLKKernel (WLCBridge)
- (uint64_t)kread64:(uint64_t)addr;
@end

@implementation WLCESP {
    CADisplayLink *_link;
    UIView *_host;
    CAShapeLayer *_fov, *_boxLayer, *_lineLayer, *_hpBg, *_hpFill, *_skeleton;
    NSMutableArray<UILabel *> *_labels;
    NSUInteger _labelCursor;
}

+ (instancetype)shared { static WLCESP *e; static dispatch_once_t o; dispatch_once(&o, ^{ e = [WLCESP new]; }); return e; }

- (instancetype)init {
    if ((self = [super init])) {
        _labels = [NSMutableArray array];
        _espEnabled = YES;
    }
    return self;
}

- (CAShapeLayer *)layerWithColor:(UIColor *)c width:(CGFloat)w z:(CGFloat)z {
    CAShapeLayer *l = [CAShapeLayer layer];
    l.strokeColor = c.CGColor;
    l.fillColor = UIColor.clearColor.CGColor;
    l.lineWidth = w;
    l.zPosition = z;
    l.contentsScale = UIScreen.mainScreen.scale;
    l.allowsEdgeAntialiasing = YES;
    return l;
}

- (void)attachToView:(UIView *)host {
    _host = host;
    _fov      = [self layerWithColor:[self colorForKey:kFovColor def:0x00E5FF] width:1 z:1];
    _boxLayer = [self layerWithColor:[self colorForKey:kBoxColor def:0xFF3B30] width:1.5 z:2];
    _lineLayer= [self layerWithColor:[self colorForKey:kLineColor def:0xFFFFFF] width:1 z:1];
    _skeleton = [self layerWithColor:[self colorForKey:kSkeletonColor def:0x34C759] width:1 z:2];
    _hpBg     = [self layerWithColor:UIColor.blackColor width:1 z:3];
    _hpFill   = [self layerWithColor:UIColor.systemGreenColor width:1 z:4];
    _hpBg.fillColor = [UIColor colorWithWhite:0 alpha:0.45].CGColor;
    _hpFill.fillColor = UIColor.systemGreenColor.CGColor;
    for (CAShapeLayer *l in @[_fov, _boxLayer, _lineLayer, _skeleton, _hpBg, _hpFill])
        [host.layer addSublayer:l];
}

- (UIColor *)colorForKey:(NSString *)key def:(uint32_t)def {
    NSInteger v = [[NSUserDefaults standardUserDefaults] integerForKey:key];
    if (!v) v = def;
    return [UIColor colorWithRed:((v >> 16) & 0xff) / 255.0
                           green:((v >> 8) & 0xff) / 255.0
                            blue:(v & 0xff) / 255.0 alpha:1];
}

- (void)start {
    [_link invalidate];
    _link = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)];
    _link.preferredFramesPerSecond = 60;
    [_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}

- (void)stop { [_link invalidate]; _link = nil; }

- (void)tick {
    if (!self.espEnabled || !_host) return;
    CGSize size = _host.bounds.size;
    WLKKernel *k = [WLKKernel shared];
    if (!k.ready || !k.unityBaseHint) return;

    uint64_t table = [k kread64:k.unityBaseHint + 0x910058];
    if (!table) return;

    UIBezierPath *boxes = [UIBezierPath bezierPath];
    UIBezierPath *lines = [UIBezierPath bezierPath];
    UIBezierPath *bones = [UIBezierPath bezierPath];
    UIBezierPath *hpFill = [UIBezierPath bezierPath];
    int count = 0;

    for (int i = 0; i < 64; i++) {
        uint64_t slot = table + 0x2d8 + i * 0x40;
        uint64_t obj = [k kread64:slot];
        if (!obj) continue;
        uint64_t comp = [k kread64:obj + 0x6d0];
        uint64_t tr = comp ? [k kread64:comp + 0x10] : 0;
        uint64_t pos = tr ? [k kread64:tr + 0x90] : 0;
        if (!pos) continue;
        float p[3]; memcpy(p, (void *)pos, 12);   // 需 vreadbuf，占位

        wlc_vec3 v = {p[0], p[1], p[2]};
        wlc_vec2 s;
        wlc_mat4 vp;                               // 由游戏相机矩阵填充
        memset(&vp, 0, sizeof(vp));
        vp.m[0][0] = vp.m[1][1] = vp.m[2][2] = vp.m[3][3] = 1;
        if (!wlc_project(&vp, v, size.width, size.height, &s)) continue;
        if (s.x < 0 || s.y < 0 || s.x > size.width || s.y > size.height) continue;

        CGFloat bw = 42, bh = 96;
        [boxes appendPath:[UIBezierPath bezierPathWithRect:CGRectMake(s.x - bw/2, s.y - bh, bw, bh)]];
        [lines moveToPoint:CGPointMake(size.width/2, size.height)];
        [lines addLineToPoint:CGPointMake(s.x, s.y)];
        [hpFill appendPath:[UIBezierPath bezierPathWithRect:CGRectMake(s.x - bw/2 - 6, s.y - bh, 3, bh)]];
        count++;
    }

    _boxLayer.path = boxes.CGPath;
    _lineLayer.path = lines.CGPath;
    _skeleton.path = bones.CGPath;
    _hpFill.path = hpFill.CGPath;
}
@end

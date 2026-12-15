#import "ModMenuController.h"
#import "Settings.h"
#import "KernelBridge.h"
#import "ProcessManager.h"
#import "ModuleScanner.h"
#import "RemoteInjector.h"
#import "ESPRenderer.h"
#import "Offsets.h"

typedef NS_ENUM(NSInteger, WLCGroup) { WLCGroupAim, WLCGroupESP, WLCGroupFire, WLCGroupMisc, WLCGroupCount };

@implementation ModMenuController {
    NSArray<NSArray<NSDictionary *> *> *_items;
    UILabel *_status;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"WUIYNLCHEAT";
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.08 alpha:1];
    _items = @[
        @[ @{@"t": @"Silent Aim",   @"k": kSilentAim},
           @{@"t": @"Aim Head",     @"k": @"AimNeck"},
           @{@"t": @"Show FOV",     @"k": @"ShowFov"} ],
        @[ @{@"t": @"Hologram ESP", @"k": kESPEnabled},
           @{@"t": @"Skeleton",     @"k": @"Skeleton"},
           @{@"t": @"Health Bar",   @"k": @"Health"} ],
        @[ @{@"t": @"Auto Fire",    @"k": kAutoFire},
           @{@"t": @"No Reload",    @"k": @"ShootNoReload"} ],
        @[ @{@"t": @"Ghost Mode",   @"k": kGhostMode},
           @{@"t": @"Fake Lag",     @"k": kFakeLag},
           @{@"t": @"Fly",          @"k": @"FlyFloating"},
           @{@"t": @"Speed",        @"k": kRunSpeed} ],
    ];

    UIView *footer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 88)];
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(20, 18, UIScreen.mainScreen.bounds.size.width - 40, 52);
    [b setTitle:@"START HUD" forState:UIControlStateNormal];
    [b setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    b.backgroundColor = [UIColor colorWithRed:0.2 green:0.55 blue:1 alpha:1];
    b.layer.cornerRadius = 12;
    [b addTarget:self action:@selector(toggleHUD) forControlEvents:UIControlEventTouchUpInside];
    [footer addSubview:b];

    _status = [[UILabel alloc] initWithFrame:CGRectMake(20, 2, UIScreen.mainScreen.bounds.size.width - 40, 16)];
    _status.font = [UIFont monospacedSystemFontOfSize:11 weight:UIFontWeightRegular];
    _status.textColor = [UIColor colorWithWhite:0.6 alpha:1];
    [footer addSubview:_status];
    self.tableView.tableFooterView = footer;
    [self refreshStatus];
}

- (void)toggleHUD {
    WLCInjector *inj = [WLCInjector shared];
    if (inj.installed) {
        [inj teardown];
        [[WLCESP shared] stop];
        return;
    }
    WLCProcess *proc = [WLCProcess shared];
    pid_t pid = [proc findPID:@FFVN_BUNDLE_ID];
    if (pid <= 0) { if (![proc launch:@FFVN_BUNDLE_ID]) return; usleep(400000); pid = [proc findPID:@FFVN_BUNDLE_ID]; }
    mach_port_t task = [proc taskFor:pid];
    if (!task) return;
    uint64_t base = [[WLCScanner shared] unityBaseInTask:task uuid:nil];
    if (!base) return;
    [[WLKKernel shared] attach];
    if (![inj prepareWithTask:task pid:pid base:base]) return;
    if (![inj installAll]) return;
    [inj startHeartbeat:0.5];
    [[WLCESP shared] start];
    [self refreshStatus];
}

- (void)refreshStatus {
    WLCInjector *i = [WLCInjector shared];
    _status.text = i.installed ? @"SESSION STATUS: Active" : @"SESSION STATUS: Standby";
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return WLCGroupCount; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return _items[s].count; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
    return @[@"NEURAL AIM", @"HOLOGRAM ESP", @"AUTO FIRE", @"PLAYER MODES"][s];
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    NSDictionary *it = _items[ip.section][ip.row];
    c.textLabel.text = it[@"t"];
    c.textLabel.textColor = UIColor.whiteColor;
    c.backgroundColor = [UIColor colorWithWhite:0.13 alpha:1];
    UISwitch *sw = [UISwitch new];
    sw.on = [[WLCSettings shared] flag:it[@"k"] fallback:NO];
    sw.tag = ip.section * 100 + ip.row;
    [sw addTarget:self action:@selector(switched:) forControlEvents:UIControlEventValueChanged];
    c.accessoryView = sw;
    return c;
}
- (void)switched:(UISwitch *)sw {
    NSInteger sec = sw.tag / 100, row = sw.tag % 100;
    NSString *key = _items[sec][row][@"k"];
    [[WLCSettings shared] setFlag:sw.isOn forKey:key];
}
@end

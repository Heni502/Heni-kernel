#import <Foundation/Foundation.h>

typedef NS_ENUM(NSInteger, WLCRemoteSegment) {
    WLCRemoteAutofire = 0,
    WLCRemoteGhost,
    WLCRemotePlayerModes,
    WLCRemoteSilent,
};

@interface WLCInjector : NSObject
+ (instancetype)shared;
@property (nonatomic, assign) mach_port_t task;
@property (nonatomic, assign) pid_t pid;
@property (nonatomic, assign) uint64_t unityBase;
@property (nonatomic, assign) uint64_t remoteBase;    // 远程 0x8000 块
@property (nonatomic, readonly) BOOL installed;

- (BOOL)prepareWithTask:(mach_port_t)task pid:(pid_t)pid base:(uint64_t)base;
- (BOOL)installSegment:(WLCRemoteSegment)seg params:(NSData *)params;
- (BOOL)installAll;
- (BOOL)verifySegment:(WLCRemoteSegment)seg;          // 0x4000 memcmp 心跳
- (void)startHeartbeat:(NSTimeInterval)interval;
- (void)stopHeartbeat;
- (void)teardown;
@end

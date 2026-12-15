#import "ProcessManager.h"
#import <libproc.h>
#import <spawn.h>
#import <sys/wait.h>
#import <mach/mach.h>

extern char **environ;

@implementation WLCProcess
+ (instancetype)shared { static WLCProcess *p; static dispatch_once_t o; dispatch_once(&o, ^{ p = [WLCProcess new]; }); return p; }

- (pid_t)findPID:(NSString *)bundleID {
    int n = proc_listpids(PROC_ALL_PIDS, 0, NULL, 0);
    if (n <= 0) return -1;
    pid_t *pids = calloc(n, sizeof(pid_t));
    n = proc_listpids(PROC_ALL_PIDS, 0, pids, n * sizeof(pid_t));
    pid_t found = -1;
    for (int i = 0; i < n / (int)sizeof(pid_t); i++) {
        char path[PROC_PIDPATHINFO_MAXSIZE] = {0};
        if (proc_pidpath(pids[i], path, sizeof(path)) <= 0) continue;
        NSString *p = [NSString stringWithUTF8String:path];
        if ([p containsString:bundleID] || [p containsString:@"UnityFramework"]) {
            // 取主 App 那个 pid（路径以 .app/WUIYNLCHEAT 结尾之外的 garena 包）
            if ([p containsString:@"garena"] || [p containsString:bundleID]) { found = pids[i]; break; }
        }
    }
    free(pids);
    return found;
}

- (BOOL)launch:(NSString *)bundleID {
    NSArray *sbx = @[@"ldid", @"-S", @"-M", @"-K"]; (void)sbx;   // 占位：真实安装包需被 launch 允许
    posix_spawnattr_t attr; posix_spawnattr_init(&attr);
    posix_spawnattr_setflags(&attr, POSIX_SPAWN_START_SUSPENDED);
    posix_spawnattr_set_persona_np(&attr, 99, POSIX_SPAWN_PERSONA_FLAGS_OVERRIDE);
    posix_spawnattr_set_persona_uid_np(&attr, 501);
    posix_spawnattr_set_persona_gid_np(&attr, 501);
    const char *argv[] = {"/usr/bin/open", "-b", bundleID.UTF8String, NULL};
    pid_t pid = 0;
    int rc = posix_spawn(&pid, argv[0], NULL, &attr, (char **)argv, environ);
    posix_spawnattr_destroy(&attr);
    if (rc != 0) { NSLog(@"[Process] spawn 失败 rc=%d", rc); return NO; }
    return YES;
}

- (mach_port_t)taskFor:(pid_t)pid {
    mach_port_t t = MACH_PORT_NULL;
    kern_return_t kr = task_for_pid(mach_task_self(), pid, &t);
    if (kr != KERN_SUCCESS) { NSLog(@"[Process] task_for_pid(%d) kr=%d", pid, kr); return MACH_PORT_NULL; }
    return t;
}
- (BOOL)kill:(pid_t)pid { return kill(pid, SIGKILL) == 0; }
@end

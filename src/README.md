# WUIYNLCHEAT — Free Fire VN HUD（越狱工程源码）

由 DOLONG 5.1（`com.dolong.ffvn` / `FFVN-MON`）逆向重建的可编译工程。
不是解包产物：这里是能生成那个 App 的源码、构建脚本与注入载荷。

## 目录

```
src/
├── Makefile                  Theos 独立 App 构建（含 -sectcreate 四段注入）
├── control                   deb 元信息
├── App/
│   ├── main.mm               UIApplicationMain
│   ├── HUDMainApplication.*  NSPrincipalClass + delegate（创建 HUD 窗口）
│   ├── HUDMainWindow.*       高层级透明窗口、三指穿透、方向跟随
│   └── Info.plist            CFBundleIdentifier com.wuiynlcheat.ffvn
├── UI/
│   ├── ModMenuController.*   主菜单（NEURAL AIM / ESP / AUTO FIRE / PLAYER MODES）
│   └── ToggleRow.*           悬浮快捷开关（FloatingFeatureControl 等价物）
├── Core/
│   ├── Offsets.h             逆向得到的 IL2CPP 结构偏移（按版本重扫）
│   ├── Settings.*            NSUserDefaults 开关（键名与样本一致）
│   ├── KernelBridge.*        libjailbreak 五路径 + jbdInitPPLRW/kread64/vreadbuf
│   ├── ProcessManager.*      proc_listpids / posix_spawn persona / task_for_pid
│   ├── ModuleScanner.*       mach_vm_region 枚举 + UnityFramework 匹配
│   └── RemoteInjector.*      mach_vm_allocate/write、task_suspend、0x4000 memcmp 心跳
├── ESP/
│   ├── ESPRenderer.*         CADisplayLink + CAShapeLayer 池（框/线/HP/FOV）
│   └── Math3D.h              World→Screen（VP 矩阵）
├── Remote/                   注入到 Free Fire 进程内执行的四段位置无关代码
│   ├── remote_common.h       槽表 wlc_slots、ldaxr/stxr 自旋锁、位构造浮点
│   ├── remote_autofire.c     __autofire  自动开火/无换弹
│   ├── remote_ghost.c        __ghost     幽灵/隐身/假延迟
│   ├── remote_playermodes.c  __playermodes 传送/飞行/加速
│   └── remote_silent.c       __silent    静默自瞄
├── scripts/
│   ├── build_remote.sh       编译 4 段 → 16KB bin
│   ├── extract_section.py    从 Mach-O .o 提取 section（无 llvm-objcopy 时用）
│   └── make_tipa.sh          打 .tipa
└── Resources/entitlements.plist
```

## 构建

```bash
export THEOS=/opt/theos
make clean && make package FINALPACKAGE=1
# 产物: packages/com.wuiynlcheat.ffvn_5.1.0_iphoneos-arm64.deb
#      build/WUIYNLCHEAT_YYYYMMDD.tipa
```

远程段单独构建（无需 Theos，纯 clang 即可）：

```bash
./scripts/build_remote.sh
# build/remote/{autofire,ghost,playermodes,silent}.bin 各 0x4000
```

## 注入流程（与样本一一对应）

1. `WLCProcess.findPID:` → `task_for_pid` → `WLCInjector.prepareWithTask:`
2. `mach_vm_allocate(0x8000, RWX)`，按段号 ×0x8000 排布，四段互不覆盖
3. `task_suspend` → `mach_vm_write` 写代码 0x4000 + 槽表（+0x2000）→ `task_resume`
4. `mach_vm_protect(RX)`，`memcmp` 校验远程 0x4000 与本地段
5. `startHeartbeat:0.5` 每 0.5s 校验，被还原即重装（样本 `.health.plist` 同义）

槽表布局：`lock / enabled / fn_world / fn_setpos / fn_component / fn_time /
local_player / player_table / target / aim_head / aim_neck / fov / flags /
interval / magic / counter / last_fire`，见 `Remote/remote_common.h`。

## 与逆向样本的差异

| 项 | 样本 DOLONG | 本工程 |
|---|---|---|
| 远程段入口 | `adr x16, 段尾; ldr [x16,off]; br x16` 指针跳板 | 显式传 `uptr slots` 参数，无数据段依赖 |
| 段内容 | 代码 1–3 KB + 内嵌指针槽 | 代码 0xd8–0x1a4 字节，槽由宿主外部写入 |
| 位构造浮点 | 用 `mov w8, imm` 直接位拼 | 同样用 `wlc_f(bits)`，避免常量池 |
| 心跳 | 0x4000 全段 memcmp + `.health.plist` | 同（`verifySegment:`） |

## 已知限制（需要在真机迭代的部分）

- `Core/Offsets.h` 里的函数地址（`fn_world` 等）是按样本调用序列推的**占位偏移**，
  必须用 IDA/Ghidra 对当前 FFVN 版本重新定位后替换。
- ESP 的相机 VP 矩阵读取（`OFF_CAMERA_MATRIX`）在 `ESPRenderer.mm` 中留了赋值点。
- ObjC 部分需在装了 Theos + iOS SDK 的 macOS/Linux 上 `make` 验证；本仓库当前环境
  只验证了 `Remote/*.c` 的 arm64 交叉编译（0 undefined symbol，纯位置无关）。

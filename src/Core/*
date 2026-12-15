// Offsets.h — 逆向自 DOLONG 5.1 的 Free Fire VN 结构偏移
// 全部为 IL2CPP / Unity 运行时对象内偏移，游戏一更新必须重扫。
#ifndef OFFSETS_H
#define OFFSETS_H

#define FFVN_BUNDLE_ID          "com.garena.ffvn"
#define FFVN_UNITY_FRAMEWORK    "UnityFramework"

// ---- 远程段布局（与样本 __TEXT.__autofire/__ghost/__playermodes/__silent 对应）----
#define REMOTE_SEG_SIZE         0x4000
#define REMOTE_ALLOC_SIZE       0x8000      // 每段独占 0x8000（代码 0x4000 + 槽 0x80）
#define SLOTS_OFFSET            0x2000      // 段内槽表偏移
#define REMOTE_MAGIC_GHOST      "GHOST010"
#define REMOTE_MAGIC_SILENT     "SILENT040"

// ---- 玩家对象 ----
#define OFF_PLAYER_ID           0x60        // int  playerId / netId
#define OFF_PLAYER_COMPONENTS   0x6d0       // ptr  组件链入口
#define OFF_PLAYER_TRANSFORM    0xd8        // ptr  Transform
#define OFF_PLAYER_VIEW         0x80        // ptr  view/controller
#define OFF_PLAYER_TEAM_FLAG    0x1000 + 0x258  // byte  可见/队伍标志（x24 基址 +0x1000）

// ---- 武器 ----
#define OFF_WEAPON_COMPONENT    0x10        // ptr  从 AUTOFIRE 目标取武器
#define OFF_WEAPON_AMMO         0x2c        // int  弹药/状态位

// ---- 相机 / 视图矩阵 ----
#define OFF_CAMERA_MATRIX       0x10        // float3x4 视图矩阵（fabs(w) ≥ 0.99998f 判定在视野）

// ---- 玩家表 ----
#define PLAYER_SLOT_COUNT       0x40        // 64 个槽（样本 add x8, x19, 0x2d8 / step 0x40）
#define PLAYER_SLOT_STRIDE      0x40
#define PLAYER_CACHE_BASE       0x2d8
#define PLAYER_ID_CACHE         0x1300
#define PLAYER_CUR_TARGET       0x12f0
#define PLAYER_ALT_TARGET       0x1370

// ---- 游戏函数槽（脚本 / 注入器填充）----
#define SLOT_FN_WORLD_POS       0x12d8      // 取世界坐标
#define SLOT_FN_SET_POS         0x12e0      // 写世界坐标（传送/飞行）
#define SLOT_FN_GET_COMPONENT   0x10
#define SLOT_FN_FIRE            0x00        // autofire 原函数
#define SLOT_FN_AIM             0x08        // silent 角度写入
#define SLOT_FN_TIME            0x08        // 帧/时间查询（silent 内共用槽位）

// ---- 参数头（注入时随段一起写入）----
#define HEADER_GHOST_SIZE       0x160
#define HEADER_SILENT_SIZE      0x88

// 键值偏移（参数结构内）
#define PARAM_ENABLED           0x14
#define PARAM_TARGET            0x28
#define PARAM_TARGET_CACHE      0x20
#define PARAM_AIM_HEAD          0x38
#define PARAM_AIM_NECK          0x3c
#define PARAM_AIM_FOV           0x40
#define PARAM_FLAGS             0x2c
#define PARAM_LOCK              0x58
#define PARAM_COUNTER           0x70
#define PARAM_MAGIC             0x138

#endif

// remote_common.h — 注入到 Free Fire VN 进程内的位置无关代码
// 设计要点（对应样本 __TEXT.__autofire/__ghost/__playermodes/__silent）：
//   1. 每段 0x4000，代码位于段首，槽表由宿主写入段内固定偏移 0x2000；
//   2. 所有函数接收 uptr slots，不做段内全局数据引用 → 无数据段、无重定位；
//   3. 只使用整数与位构造浮点，避免常量池落到 __const。
// 编译：clang -target arm64-apple-ios15.0 -O2 -fPIC -ffreestanding -c
#ifndef REMOTE_COMMON_H
#define REMOTE_COMMON_H

typedef unsigned char      u8;
typedef unsigned short     u16;
typedef unsigned int       u32;
typedef unsigned long long u64;
typedef unsigned long      uptr;

#define WLC_INLINE static inline __attribute__((always_inline))
#define WLC_FN __attribute__((used, noinline, visibility("default")))

#define SLOTS_OFFSET        0x2000      // 段内槽表偏移（宿主写入）
#define OFF_PLAYER_ID       0x60
#define OFF_PLAYER_COMP     0x6d0
#define OFF_PLAYER_VIEW     0x80
#define OFF_PLAYER_TRANS   0xd8
#define OFF_VISIBLE_FLAG    0x1258      // view + 0x1000 + 0x258
#define OFF_TRANS_POS       0x90
#define SLOT_STRIDE         0x40
#define SLOT_COUNT          0x40
#define CACHE_BASE          0x2d8

// 段内槽表布局（宿主按此写游戏函数地址与参数）
typedef struct {
    volatile u32 lock;        // +0x00
    volatile u32 enabled;     // +0x04
    uptr fn_world;            // +0x08 取世界坐标
    uptr fn_setpos;           // +0x10 写世界坐标 / 角度
    uptr fn_component;        // +0x18 取组件
    uptr fn_time;             // +0x20 取帧时间
    uptr local_player;        // +0x28
    uptr player_table;        // +0x30
    uptr target;              // +0x38
    u32  aim_head;            // +0x40
    u32  aim_neck;            // +0x44
    u32  fov;                 // +0x48
    u32  flags;               // +0x4c
    u32  interval;            // +0x50 射速间隔
    u32  magic;               // +0x54
    u64  counter;             // +0x58
    u64  last_fire;           // +0x60
} wlc_slots;

WLC_INLINE float wlc_f(u32 bits) { float f; __builtin_memcpy(&f, &bits, 4); return f; }
WLC_INLINE u64 wlc_r64(uptr a) { return *(volatile u64 *)a; }
WLC_INLINE u32 wlc_r32(uptr a) { return *(volatile u32 *)a; }
WLC_INLINE u8  wlc_r8 (uptr a) { return *(volatile u8  *)a; }
WLC_INLINE void wlc_w64(uptr a, u64 v) { *(volatile u64 *)a = v; }
WLC_INLINE void wlc_w32(uptr a, u32 v) { *(volatile u32 *)a = v; }

WLC_INLINE int wlc_trylock(wlc_slots *s) {
    u32 old; int rc;
    __asm__ volatile("ldaxr %w0, [%1]" : "=&r"(old) : "r"(&s->lock) : "memory");
    if (old) { __asm__ volatile("clrex" ::: "memory"); return 0; }
    __asm__ volatile("stxr %w0, %w1, [%2]" : "=&r"(rc) : "r"(1), "r"(&s->lock) : "memory");
    return rc == 0;
}
WLC_INLINE void wlc_unlock(wlc_slots *s) {
    __asm__ volatile("dmb ish" ::: "memory");
    s->lock = 0;
    __asm__ volatile("dmb ish" ::: "memory");
}

#endif

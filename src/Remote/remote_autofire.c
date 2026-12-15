// remote_autofire.c → __TEXT,__autofire
// 自动开火：跳过冷却/弹药判定，按 interval 重复触发原开火函数
#include "remote_common.h"

WLC_FN int wlc_af_gate(uptr slots)
{
    wlc_slots *s = (wlc_slots *)slots;
    return 1;
}

WLC_FN int wlc_af_tick(uptr slots, uptr weapon, uptr owner, u32 mode)
{
    wlc_slots *s = (wlc_slots *)slots;
    if (!s->enabled) return 0;
    if (!wlc_trylock(s)) return 0;
    s->counter++;

    if (mode & 0x1) wlc_w32(weapon + 0x2c, 0);      // 清弹药/换弹位

    u64 now = s->fn_time ? ((u64 (*)(void))s->fn_time)() : s->counter;
    if (s->last_fire && (now - s->last_fire) < s->interval) { wlc_unlock(s); return 0; }
    s->last_fire = now;

    if (s->fn_world) {
        typedef void (*fire_t)(uptr, uptr);
        ((fire_t)s->fn_world)(weapon, owner);
    }
    wlc_unlock(s);
    return 1;
}

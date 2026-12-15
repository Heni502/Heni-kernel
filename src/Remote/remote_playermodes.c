// remote_playermodes.c → __TEXT,__playermodes
// 玩家模式：遍历 64 槽玩家缓存，按 mode 写坐标/速度（传送 / 飞行 / 加速）
#include "remote_common.h"

WLC_FN int wlc_pm_tick(uptr slots, int mode, uptr local, uptr table, float speed, float height)
{
    wlc_slots *s = (wlc_slots *)slots;
    if (!s->enabled || !table) return 0;
    if (!wlc_trylock(s)) return 0;

    int moved = 0;
    for (int i = 0; i < SLOT_COUNT; i++) {
        uptr slot = table + CACHE_BASE + (uptr)i * SLOT_STRIDE;
        uptr obj = wlc_r64(slot);
        if (!obj || obj == local) continue;
        if (wlc_r32(obj + OFF_PLAYER_ID) != wlc_r32(slot + 0x2c)) continue;

        uptr comp = wlc_r64(obj + OFF_PLAYER_COMP);
        uptr tr = comp ? wlc_r64(comp + 0x10) : 0;
        uptr pos = tr ? wlc_r64(tr + OFF_TRANS_POS) : 0;
        if (!pos) continue;

        if (mode == 0) {                       // 传送：贴到目标
            if (!s->target) continue;
            uptr tc = wlc_r64(s->target + OFF_PLAYER_COMP);
            uptr tt = tc ? wlc_r64(tc + 0x10) : 0;
            uptr tp = tt ? wlc_r64(tt + OFF_TRANS_POS) : 0;
            if (tp) { *(volatile u64 *)pos = *(volatile u64 *)tp;
                      *(volatile u32 *)(pos + 8) = *(volatile u32 *)(tp + 8); moved++; }
        } else if (mode == 1) {                // 飞行：Y 抬升
            u32 raw = wlc_r32(pos + 4);
            float y = wlc_f(raw);
            y += height;
            __builtin_memcpy(&raw, &y, 4);
            wlc_w32(pos + 4, raw);
            moved++;
        } else if (mode == 2 && s->fn_setpos) { // 加速
            typedef void (*setf)(uptr, float);
            ((setf)s->fn_setpos)(tr, speed);
            moved++;
        }
    }
    wlc_unlock(s);
    return moved;
}

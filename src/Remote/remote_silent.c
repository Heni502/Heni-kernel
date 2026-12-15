// remote_silent.c → __TEXT,__silent
// 静默自瞄：选最近可见目标，直接写开火角度（相机不动）
#include "remote_common.h"

WLC_INLINE int wlc_visible(uptr player)
{
    uptr view = wlc_r64(player + OFF_PLAYER_VIEW);
    if (!view) return 0;
    return (wlc_r8(view + OFF_VISIBLE_FLAG) & 1) != 0;
}

WLC_FN uptr wlc_sa_pick(uptr slots, uptr *list, int n, uptr me, float maxDist)
{
    (void)slots;
    uptr best = 0;
    float bestD = maxDist;
    for (int i = 0; i < n; i++) {
        uptr p = list[i];
        if (!p || p == me || !wlc_visible(p)) continue;
        uptr comp = wlc_r64(p + OFF_PLAYER_COMP);
        uptr tr = comp ? wlc_r64(comp + 0x10) : 0;
        uptr pos = tr ? wlc_r64(tr + OFF_TRANS_POS) : 0;
        if (!pos) continue;
        float d = 0;
        (void)d;
        u32 r = wlc_r32(pos + 4);
        float y = wlc_f(r);
        // 简化距离：用缓存槽内的距离字段（+0x34）
        u32 ds = wlc_r32(p + 0x34);
        float dist = wlc_f(ds);
        (void)y;
        if (dist < bestD) { bestD = dist; best = p; }
    }
    return best;
}

WLC_FN int wlc_sa_tick(uptr slots, uptr me, uptr *outTarget)
{
    wlc_slots *s = (wlc_slots *)slots;
    if (!s->enabled || !s->fn_setpos || !s->local_player) return 0;
    if (!wlc_trylock(s)) return 0;

    uptr tgt = wlc_sa_pick(slots, (uptr *)s->player_table,
                           SLOT_COUNT, s->local_player, wlc_f(s->fov));
    s->target = tgt;
    if (outTarget) *outTarget = tgt;
    if (!tgt) { wlc_unlock(s); return 0; }

    uptr comp = wlc_r64(tgt + OFF_PLAYER_COMP);
    uptr tr = comp ? wlc_r64(comp + 0x10) : 0;
    uptr pos = tr ? wlc_r64(tr + OFF_TRANS_POS) : 0;
    if (!pos) { wlc_unlock(s); return 0; }

    float aim[4];
    __builtin_memcpy(aim, (void *)pos, 12);
    aim[1] += (s->flags & 1) ? wlc_f(s->aim_head) : wlc_f(s->aim_neck);
    aim[3] = wlc_f(s->fov);

    typedef void (*aimfn)(uptr, float *);
    ((aimfn)s->fn_setpos)(tr, aim);

    s->counter++;
    wlc_unlock(s);
    return 1;
}

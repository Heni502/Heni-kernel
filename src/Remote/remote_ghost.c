// remote_ghost.c → __TEXT,__ghost
// 幽灵/隐身：翻转可见性位；flags&2 时做坐标抖动（FakeLag）
#include "remote_common.h"

WLC_FN int wlc_ghost_tick(uptr slots, uptr self, int phase)
{
    wlc_slots *s = (wlc_slots *)slots;
    if (!s->enabled) return 0;
    if (!wlc_trylock(s)) return 0;
    s->counter++;

    uptr me = self;
    if (me && s->local_player && me != s->local_player) { wlc_unlock(s); return 0; }

    uptr comp = me ? wlc_r64(me + OFF_PLAYER_COMP) : 0;
    uptr tr = comp ? wlc_r64(comp + 0x10) : 0;
    if (!tr) { wlc_unlock(s); return 0; }

    uptr view = wlc_r64(me + OFF_PLAYER_VIEW);
    if (view) {
        uptr flag = view + OFF_VISIBLE_FLAG;
        if (wlc_r8(flag) & 1) wlc_w32(flag, 0);
    }

    if (s->flags & 0x2) {
        uptr pos = wlc_r64(tr + OFF_TRANS_POS);
        if (pos) {
            u32 raw = wlc_r32(pos);
            float x = wlc_f(raw);
            x += (phase & 1) ? wlc_f(0x3c000000) : wlc_f(0x3b800000);
            __builtin_memcpy(&raw, &x, 4);
            wlc_w32(pos, raw);
        }
    }
    wlc_unlock(s);
    return 1;
}

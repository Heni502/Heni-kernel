#ifndef MATH3D_H
#define MATH3D_H
#include <math.h>

typedef struct { float m[4][4]; } wlc_mat4;
typedef struct { float x, y, z; } wlc_vec3;
typedef struct { float x, y; } wlc_vec2;

static inline int wlc_project(const wlc_mat4 *vp, wlc_vec3 p, float w, float h, wlc_vec2 *out) {
    float cx = vp->m[0][0]*p.x + vp->m[0][1]*p.y + vp->m[0][2]*p.z + vp->m[0][3];
    float cy = vp->m[1][0]*p.x + vp->m[1][1]*p.y + vp->m[1][2]*p.z + vp->m[1][3];
    float cw = vp->m[3][0]*p.x + vp->m[3][1]*p.y + vp->m[3][2]*p.z + vp->m[3][3];
    if (cw <= 0.001f) return 0;
    out->x = (cx / cw * 0.5f + 0.5f) * w;
    out->y = (1.0f - (cy / cw * 0.5f + 0.5f)) * h;
    return 1;
}
#endif

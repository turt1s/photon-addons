#if !defined INCLUDE_MISC_EXTRA_GLOW
#define INCLUDE_MISC_EXTRA_GLOW

// [Patch r33] More glowing things. Slot s = material mask - 160
// (voxel id 109 + s, light table index 72 + s).
//  0 respawn anchor     1 ender chest, glow ink   2 conduit, heart of the sea
//  3 orange (vault, blaze, magma cream, fire charge, fireballs)
//  4 ominous vault      5 firefly bush, glowstone dust   6 dragon egg
//  7 XP bottle          8 dragon's breath / fireball     9 shulker bullet
// 10 glow only (solid)  11 glow only (see-through block)
const float[16] extra_glow_threshold = float[16](
    0.45, 0.0, 0.35, 0.45, 0.45, 0.55, 0.25, 0.40, 0.35, 0.50, 0.50, 0.50, 0.5, 0.5, 0.5, 0.5
);
const bool[16] extra_glow_has_light = bool[16](
    true, true, true, true, true, true, true, true, true, true, false, false, false, false, false, false
);
const vec3[16] extra_glow_light_srgb = vec3[16](
    vec3(0.60, 0.20, 1.00), vec3(0.20, 1.00, 0.80), vec3(0.35, 0.85, 1.00), vec3(1.00, 0.50, 0.15),
    vec3(0.30, 0.60, 1.00), vec3(1.00, 0.85, 0.35), vec3(0.60, 0.15, 1.00), vec3(0.70, 1.00, 0.30),
    vec3(1.00, 0.20, 0.90), vec3(1.00, 0.95, 0.85), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0)
);

bool is_extra_glow(uint mask) { return 160u <= mask && mask < 176u; }

#endif

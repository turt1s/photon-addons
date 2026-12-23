#if !defined INCLUDE_MISC_EXTRA_GLOW
#define INCLUDE_MISC_EXTRA_GLOW

// [Patch r33/r35] More glowing things. 32 slots: material masks 160-175 (slots
// 0-15; placed light blocks use these, voxel id 109 + slot) and 192-207 (slots 16-31).
// Light table index 72 + slot.
//  0 (mask 160): respawn anchor 4 charges
//  1 (mask 161): respawn anchor 1 charge
//  2 (mask 162): respawn anchor 2 charges
//  3 (mask 163): respawn anchor 3 charges
//  4 (mask 164): conduit in water
//  5 (mask 165): conduit in air
//  6 (mask 166): vault, blaze, fire charge, fireballs
//  7 (mask 167): ominous vault
//  8 (mask 168): firefly bush
//  9 (mask 169): dragon egg
// 10 (mask 170): glow only
// 11 (mask 171): glow only, see-through
// 12 (mask 172): ender chest (no light)
// 13 (mask 173): glow ink sac
// 14 (mask 174): heart of the sea
// 15 (mask 175): XP bottle
// 16 (mask 192): dragon's breath / fireball
// 17 (mask 193): shulker bullet
// 18 (mask 194): magma cream
// 19 (mask 195): glowstone dust (warm)
// 20 (mask 196): conduit held
// 21 (mask 197): prismarine crystals (dim)
// 22 (mask 198): glow item frame (subtle)
// 23 (mask 199): respawn anchor item
// 24 (mask 200): redstone dust (dim, not dropped)
// 26 (mask 202): totem of undying
const float[32] extra_glow_threshold = float[32](0.45, 0.45, 0.45, 0.45, 0.35, 0.35, 0.45, 0.45, 0.55, 0.25, 0.50, 0.50, 0.00, 0.00, 0.35, 0.40, 0.35, 0.50, 0.45, 0.55, 0.35, 0.50, 0.30, 9.00, 0.50, 0.45, 0.50, 0.50, 0.50, 0.50, 0.50, 0.50);
const float[32] extra_glow_k = float[32](1.00, 1.00, 1.00, 1.00, 0.90, 0.60, 1.00, 1.00, 1.00, 1.00, 0.60, 0.60, 1.00, 1.00, 0.90, 1.00, 1.00, 1.00, 0.65, 1.00, 0.70, 0.35, 0.35, 1.00, 0.35, 1.00, 0.25, 0.60, 0.60, 0.60, 0.60, 0.60);
const int[32] extra_glow_rule = int[32](0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 1, 1, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0); // 0 bright pixels, 1 cyan hue, 2 purple hue (breathes), 3 warm tint
const bool[32] extra_glow_has_light = bool[32](true, true, true, true, true, true, true, true, true, true, false, false, true, true, true, true, true, true, true, true, true, false, false, false, false, false, true, false, false, false, false, false);
const vec3[32] extra_glow_light_srgb = vec3[32](vec3(0.60, 0.20, 1.00), vec3(0.60, 0.20, 1.00), vec3(0.60, 0.20, 1.00), vec3(0.60, 0.20, 1.00), vec3(0.35, 0.85, 1.00), vec3(0.35, 0.85, 1.00), vec3(1.00, 0.50, 0.15), vec3(0.30, 0.60, 1.00), vec3(1.00, 0.85, 0.35), vec3(0.60, 0.15, 1.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.20, 1.00, 0.80), vec3(0.20, 1.00, 0.80), vec3(0.35, 0.85, 1.00), vec3(0.70, 1.00, 0.30), vec3(1.00, 0.20, 0.90), vec3(1.00, 0.95, 0.85), vec3(1.00, 0.50, 0.15), vec3(1.00, 0.55, 0.27), vec3(0.35, 0.85, 1.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(1.00, 0.68, 0.26), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00), vec3(0.00, 0.00, 0.00));

bool is_extra_glow(uint mask) { return (160u <= mask && mask < 176u) || (192u <= mask && mask < 208u && mask != 199u); } // 199 = armor items
int extra_glow_slot(uint mask) { return mask < 176u ? int(mask) - 160 : int(mask) - 192 + 16; }
int extra_glow_slot_of_id(int id) {
    return (10160 <= id && id < 10176) ? id - 10160 : (10192 <= id && id < 10208) ? id - 10192 + 16 : -1;
}

#endif

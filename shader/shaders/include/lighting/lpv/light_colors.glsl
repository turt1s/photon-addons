#if !defined INCLUDE_LIGHTING_LPV_LIGHT_COLORS
#define INCLUDE_LIGHTING_LPV_LIGHT_COLORS

const vec3[104] light_color = vec3[104](
    vec3(1.00, 1.00, 1.00) * 12.0, // Strong white light
    vec3(1.00, 1.00, 1.00) * 6.0, // Medium white light
    vec3(1.00, 1.00, 1.00) * 1.0, // Weak white light
    vec3(1.00, 0.55, 0.27) * 14.0, // Strong golden light
    vec3(1.00, 0.57, 0.30) * 8.0, // Medium golden light
    vec3(1.00, 0.57, 0.30) * 6.0, // Weak golden light
    vec3(1.00, 0.18, 0.10) * 5.0, // Redstone components
    vec3(1.00, 0.38, 0.10) * 7.0, // Lava
    vec3(1.00, 0.45, 0.10) * 9.0, // Medium orange light
    vec3(1.00, 0.63, 0.15) * 4.0, // Brewing stand
    vec3(1.00, 0.57, 0.30) * 12.0, // Medium golden light
    vec3(0.45, 0.73, 1.00) * 6.0, // Soul lights
    vec3(0.45, 0.73, 1.00) * 14.0, // Beacon
    vec3(0.75, 1.00, 0.83) * 3.0, // Sculk
    vec3(0.75, 1.00, 0.83) * 1.0, // End portal frame
    vec3(0.60, 0.10, 1.00) * 2.5, // Pink glow
    vec3(0.75, 1.00, 0.50) * 1.0, // Sea pickle
    vec3(1.00, 0.50, 0.25) * 4.0, // Nether plants
    vec3(1.00, 0.57, 0.30) * 8.0, // Medium golden light
    vec3(1.00, 0.65, 0.30) * 8.0, // Ochre froglight
    vec3(0.86, 1.00, 0.44) * 8.0, // Verdant froglight
    vec3(0.75, 0.44, 1.00) * 8.0, // Pearlescent froglight
    vec3(0.60, 0.10, 1.00) * 2.0, // Enchanting table
    vec3(0.75, 0.44, 1.00) * 4.0, // Amethyst cluster
    vec3(0.75, 0.44, 1.00) * 4.0, // Calibrated sculk sensor
    vec3(0.75, 1.00, 0.83) * 6.0, // Active sculk sensor
    vec3(1.00, 0.18, 0.10) * 3.3, // Redstone block
    vec3(1.00, 0.50, 0.25) * 3.0, // Open eyeblossom
    vec3(0.85, 1.3, 1.0) * 3.9, // Copper torch and lanterns
    vec3(1.00, 0.57, 0.30) * 8.0, // Copper Bulbs
    vec3(0.60, 0.10, 1.00) * 12.0, // Nether portal
    vec3(0.0), // End portal
    // [Patch ores] Ore lights (block ids 81-91 -> index 32-42)
    vec3(0.70, 0.70, 0.80) * 1.0 * ORE_LIGHT_STRENGTH, // Coal ore
    vec3(1.00, 0.78, 0.62) * 2.0 * ORE_LIGHT_STRENGTH, // Iron ore
    vec3(1.00, 0.50, 0.25) * 2.0 * ORE_LIGHT_STRENGTH, // Copper ore
    vec3(1.00, 0.78, 0.20) * 2.5 * ORE_LIGHT_STRENGTH, // Gold ore
    vec3(1.00, 0.12, 0.06) * 2.5 * ORE_LIGHT_STRENGTH, // Redstone ore (unlit)
    vec3(0.20, 0.35, 1.00) * 2.5 * ORE_LIGHT_STRENGTH, // Lapis ore
    vec3(0.30, 0.95, 1.00) * 3.0 * ORE_LIGHT_STRENGTH, // Diamond ore
    vec3(0.20, 1.00, 0.40) * 3.0 * ORE_LIGHT_STRENGTH, // Emerald ore
    vec3(1.00, 0.95, 0.90) * 1.5 * ORE_LIGHT_STRENGTH, // Nether quartz ore
    vec3(1.00, 0.75, 0.20) * 2.0 * ORE_LIGHT_STRENGTH, // Nether gold ore
    vec3(0.90, 0.55, 0.40) * 2.0 * ORE_LIGHT_STRENGTH, // Ancient debris
    vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0),
    // [Patch enchant dropped] dim light from dropped enchanted items (voxel ids 92-107)
    vec3(1.00, 0.75, 1.00) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // default pink
    vec3(0.10, 0.60, 1.00) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // sharpness light blue
    vec3(1.00, 0.68, 0.02) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // smite / channeling / quick charge yellow
    vec3(1.00, 0.03, 0.03) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // bane red
    vec3(0.83, 0.91, 1.00) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // silk touch white
    vec3(0.04, 1.00, 0.10) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // fortune green
    vec3(1.00, 0.23, 0.01) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // breach orange
    vec3(0.05, 0.75, 1.00) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // density aqua
    vec3(0.60, 1.00, 0.92) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // wind burst mint
    vec3(0.02, 1.00, 0.55) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // lunge teal
    vec3(0.40, 0.10, 1.00) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // infinity / multishot purple
    vec3(0.30, 1.00, 0.04) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // mending lime
    vec3(1.00, 0.05, 0.30) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // piercing pink-red
    vec3(0.01, 0.30, 1.00) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // riptide blue
    vec3(0.05, 1.00, 0.35) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // loyalty green
    vec3(1.00, 1.00, 0.55) * 1.5 * DROPPED_GLOW_LIGHT_STRENGTH, // xp bottle / totem yellow
    // [Patch dropped lights] voxel id 108 -> index 64
    vec3(1.00, 0.57, 0.30) * 2.0 * DROPPED_GLOW_LIGHT_STRENGTH, // warm golden (dropped torches, glowstone...)
    vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0), vec3(0.0),
    // [Patch r35] more glowing things (slot s -> index 72 + s)
    vec3(0.60, 0.20, 1.00) * 10.00 * EXTRA_LIGHT_SCALE, // 0 respawn anchor 4 charges
    vec3(0.60, 0.20, 1.00) * 2.50 * EXTRA_LIGHT_SCALE, // 1 respawn anchor 1 charge
    vec3(0.60, 0.20, 1.00) * 5.00 * EXTRA_LIGHT_SCALE, // 2 respawn anchor 2 charges
    vec3(0.60, 0.20, 1.00) * 7.50 * EXTRA_LIGHT_SCALE, // 3 respawn anchor 3 charges
    vec3(0.35, 0.85, 1.00) * 10.00 * EXTRA_LIGHT_SCALE, // 4 conduit in water
    vec3(0.35, 0.85, 1.00) * 3.00 * EXTRA_LIGHT_SCALE, // 5 conduit in air
    vec3(1.00, 0.50, 0.15) * 6.00 * EXTRA_LIGHT_SCALE, // 6 vault, blaze, fire charge, fireballs
    vec3(0.30, 0.60, 1.00) * 5.00 * EXTRA_LIGHT_SCALE, // 7 ominous vault
    vec3(1.00, 0.85, 0.35) * 2.50 * EXTRA_LIGHT_SCALE, // 8 firefly bush
    vec3(0.60, 0.15, 1.00) * 1.00 * EXTRA_LIGHT_SCALE, // 9 dragon egg
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 10 glow only
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 11 glow only, see-through
    vec3(0.20, 1.00, 0.80) * 1.50 * EXTRA_LIGHT_SCALE, // 12 [Patch r39] ender chest
    vec3(0.20, 1.00, 0.80) * 4.00 * EXTRA_LIGHT_SCALE, // 13 glow ink sac
    vec3(0.35, 0.85, 1.00) * 10.00 * EXTRA_LIGHT_SCALE, // 14 heart of the sea
    vec3(0.70, 1.00, 0.30) * 3.00 * EXTRA_LIGHT_SCALE, // 15 XP bottle
    vec3(1.00, 0.20, 0.90) * 6.00 * EXTRA_LIGHT_SCALE, // 16 dragon's breath / fireball
    vec3(1.00, 0.95, 0.85) * 4.00 * EXTRA_LIGHT_SCALE, // 17 shulker bullet
    vec3(1.00, 0.50, 0.15) * 4.00 * EXTRA_LIGHT_SCALE, // 18 magma cream
    vec3(1.00, 0.55, 0.27) * 2.50 * EXTRA_LIGHT_SCALE, // 19 glowstone dust (warm)
    vec3(0.35, 0.85, 1.00) * 1.50 * EXTRA_LIGHT_SCALE, // 20 conduit held
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 21 prismarine crystals (dim)
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 22 glow item frame (subtle)
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 23 respawn anchor item
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 24 redstone dust (dim, not dropped)
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 25 spare
    vec3(1.00, 0.68, 0.26) * 2.50 * EXTRA_LIGHT_SCALE, // 26 [Patch r59] totem of undying
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 27 spare
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 28 spare
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 29 spare
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE, // 30 spare
    vec3(0.00, 0.00, 0.00) * 0.00 * EXTRA_LIGHT_SCALE // last
);

const vec3[16] tint_color = vec3[16](
    vec3(1.0, 0.1, 0.1), // Red
    vec3(1.0, 0.5, 0.1), // Orange
    vec3(1.0, 1.0, 0.1), // Yellow
    vec3(0.7, 0.7, 0.0), // Brown
    vec3(0.1, 1.0, 0.1), // Green
    vec3(0.5, 1.0, 0.5), // Lime
    vec3(0.1, 0.1, 1.0), // Blue
    vec3(0.5, 0.5, 1.0), // Light blue
    vec3(0.1, 1.0, 1.0), // Cyan
    vec3(0.7, 0.1, 1.0), // Purple
    vec3(1.0, 0.1, 1.0), // Magenta
    vec3(1.0, 0.5, 1.0), // Pink
    vec3(0.1, 0.1, 0.1), // Black
    vec3(0.9, 0.9, 0.9), // White
    vec3(0.3, 0.3, 0.3), // Gray
    vec3(0.7, 0.7, 0.7) // Light gray
);

#endif // INCLUDE_LIGHTING_LPV_LIGHT_COLORS

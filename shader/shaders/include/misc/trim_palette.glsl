#ifndef INCLUDE_MISC_TRIM_PALETTE
#define INCLUDE_MISC_TRIM_PALETTE
// [Patch trim palette] Vanilla 1.21.11 armor trim palette colours (trims/color_palettes,
// normal and _darker). A trim pixel is one of 8 shades of its material, from near-white
// to near-black. Lights that took the colour of "whichever pixel drew last" jumped
// between those shades every frame (light/dark blue flicker on diamond). Map any trim
// pixel to its material instead, then use one fixed colour per material.
// Material order: quartz, iron, netherite, redstone, copper, gold, emerald, diamond,
// lapis, amethyst, resin

#define TRIM_PALETTE_SIZE 128
const vec3[128] trim_palette_colors = vec3[128](
        vec3(242,239,237),
        vec3(246,234,223),
        vec3(227,219,196),
        vec3(182,173,150),
        vec3(144,142,128),
        vec3(101,97,86),
        vec3(69,67,60),
        vec3(42,40,34),
        vec3(197,210,212),
        vec3(191,201,200),
        vec3(157,170,170),
        vec3(123,137,137),
        vec3(113,125,125),
        vec3(101,112,112),
        vec3(87,99,99),
        vec3(70,81,81),
        vec3(162,176,179),
        vec3(138,146,145),
        vec3(111,118,118),
        vec3(87,99,99),
        vec3(61,73,73),
        vec3(49,59,59),
        vec3(43,52,52),
        vec3(29,40,40),
        vec3(90,87,90),
        vec3(68,58,59),
        vec3(49,46,49),
        vec3(47,39,39),
        vec3(35,30,30),
        vec3(26,22,22),
        vec3(16,12,12),
        vec3(9,7,7),
        vec3(46,40,41),
        vec3(40,36,37),
        vec3(40,29,29),
        vec3(36,26,26),
        vec3(31,23,23),
        vec3(29,19,19),
        vec3(20,15,15),
        vec3(11,9,9),
        vec3(230,32,8),
        vec3(189,32,8),
        vec3(151,22,7),
        vec3(120,17,1),
        vec3(101,11,1),
        vec3(82,13,6),
        vec3(54,8,3),
        vec3(29,5,2),
        vec3(227,130,108),
        vec3(180,104,77),
        vec3(154,71,44),
        vec3(121,60,40),
        vec3(109,52,32),
        vec3(95,43,24),
        vec3(76,32,16),
        vec3(61,24,11),
        vec3(123,65,53),
        vec3(107,54,40),
        vec3(89,42,25),
        vec3(76,36,22),
        vec3(64,30,17),
        vec3(54,25,15),
        vec3(41,20,12),
        vec3(27,14,8),
        vec3(255,253,144),
        vec3(236,217,63),
        vec3(222,177,45),
        vec3(177,103,18),
        vec3(160,69,10),
        vec3(128,53,3),
        vec3(113,45,0),
        vec3(87,35,0),
        vec3(194,156,42),
        vec3(186,131,39),
        vec3(163,95,20),
        vec3(137,71,12),
        vec3(128,53,3),
        vec3(113,45,0),
        vec3(87,35,0),
        vec3(62,27,3),
        vec3(130,246,173),
        vec3(14,199,84),
        vec3(17,160,54),
        vec3(16,123,36),
        vec3(14,114,34),
        vec3(9,99,27),
        vec3(3,80,19),
        vec3(2,61,14),
        vec3(203,255,245),
        vec3(110,236,210),
        vec3(44,186,168),
        vec3(29,150,154),
        vec3(12,120,141),
        vec3(7,101,120),
        vec3(4,81,95),
        vec3(1,60,71),
        vec3(21,179,161),
        vec3(10,156,161),
        vec3(4,129,133),
        vec3(2,116,114),
        vec3(6,93,91),
        vec3(9,81,72),
        vec3(3,70,66),
        vec3(4,64,62),
        vec3(65,110,151),
        vec3(28,77,156),
        vec3(33,73,123),
        vec3(18,51,101),
        vec3(17,46,99),
        vec3(12,40,90),
        vec3(9,30,69),
        vec3(5,22,54),
        vec3(201,143,243),
        vec3(154,92,198),
        vec3(108,73,170),
        vec3(82,54,135),
        vec3(66,39,118),
        vec3(54,28,106),
        vec3(36,12,83),
        vec3(23,6,59),
        vec3(255,195,84),
        vec3(246,159,59),
        vec3(240,133,42),
        vec3(236,114,20),
        vec3(219,95,16),
        vec3(199,73,10),
        vec3(165,59,17),
        vec3(128,42,26)
);

uint trim_material_from_srgb(vec3 color_srgb) {
    const uint[128] palette_material = uint[128](0u, 0u, 0u, 0u, 0u, 0u, 0u, 0u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 1u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 2u, 3u, 3u, 3u, 3u, 3u, 3u, 3u, 3u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 4u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 5u, 6u, 6u, 6u, 6u, 6u, 6u, 6u, 6u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 7u, 8u, 8u, 8u, 8u, 8u, 8u, 8u, 8u, 9u, 9u, 9u, 9u, 9u, 9u, 9u, 9u, 10u, 10u, 10u, 10u, 10u, 10u, 10u, 10u);
    vec3 c = color_srgb * 255.0;
    float best_d = 1e9;
    uint best = 0u;
    for (int i = 0; i < 128; ++i) {
        vec3 d = c - trim_palette_colors[i];
        float dd = dot(d, d);
        if (dd < best_d) { best_d = dd; best = palette_material[i]; }
        if (dd < 0.25) break; // [Patch r55] exact match, nothing can be closer
    }
    return best;
}

// [Patch r55] false = certainly no palette colour within 1.5 units (what every caller
// asks), so the 128-colour search is skipped. One bit per channel value that is within
// 1 of a palette colour; texture colours are whole numbers in these units.
bool trim_palette_possible(vec3 color_srgb) {
    const uint[8] red_bits = uint[8](0xFFFFFFFFu, 0xF0E7FFBFu, 0xCFCE38FFu, 0x9F87FC71u, 0xFFC38F0Fu, 0xFEFF007Fu, 0xFC001FFFu, 0xC0EFB8FCu);
    const uint[8] green_bits = uint[8](0xFFFFFFF0u, 0xFEFCFFFFu, 0xF9C7F7FFu, 0x7FFFE3FFu, 0xF8EFE77Fu, 0x0E1FFE03u, 0x1F0E07DCu, 0xF0E1FE00u);
    const uint[8] blue_bits = uint[8](0xFFFFFFFFu, 0xFCFF7FFFu, 0xDEFF77FFu, 0xFFEFBE7Du, 0x3FE7F7F3u, 0x001C7F87u, 0xC03E03F8u, 0x007C7001u);
    uvec3 c = uvec3(clamp(color_srgb, 0.0, 1.0) * 255.0 + 0.5);
    return ((red_bits[c.r >> 5u] >> (c.r & 31u)) & (green_bits[c.g >> 5u] >> (c.g & 31u)) &
        (blue_bits[c.b >> 5u] >> (c.b & 31u)) & 1u) != 0u;
}

// [Patch r19] distance (0-255 units) to the nearest vanilla trim palette colour
// (1000 = not close to any)
float trim_palette_distance(vec3 color_srgb) {
    if (!trim_palette_possible(color_srgb)) return 1000.0; // [Patch r55]
    vec3 c = color_srgb * 255.0;
    float best_d = 1e9;
    for (int i = 0; i < TRIM_PALETTE_SIZE; ++i) {
        vec3 d = c - trim_palette_colors[i];
        best_d = min(best_d, dot(d, d));
    }
    return sqrt(best_d);
}

vec3 trim_material_srgb(uint material) {
    const vec3[11] canonical = vec3[11](vec3(246,234,223), vec3(191,201,200), vec3(68,58,59), vec3(189,32,8), vec3(180,104,77), vec3(236,217,63), vec3(14,199,84), vec3(110,236,210), vec3(28,77,156), vec3(154,92,198), vec3(246,159,59));
    return canonical[min(material, 10u)] / 255.0;
}

vec3 trim_canonical_srgb(vec3 color_srgb) {
    return trim_material_srgb(trim_material_from_srgb(color_srgb));
}

#endif // INCLUDE_MISC_TRIM_PALETTE

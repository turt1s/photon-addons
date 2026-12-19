#ifndef INCLUDE_LIGHTING_ENCHANT_LIGHT
#define INCLUDE_LIGHTING_ENCHANT_LIGHT
// [Patch enchant light] The hand programs store the colour of the Enchantment
// Outlines glow they draw (one slot per screen half = per hand). Lighting reads
// it this frame or the last one, so draw order doesn't matter.

uniform int enchant_frame;

#if defined ENCHANT_GLOW && defined ENCHANT_LIGHTS && defined SELF_LIGHTS && defined IS_IRIS
#define ENCHANT_LIGHTS_ACTIVE

#if defined PROGRAM_GBUFFERS_HAND || defined PROGRAM_GBUFFERS_HAND_WATER
writeonly uniform uimage2D enchant_hand_img;

void store_enchant_glow(vec3 color_srgb, float screen_x) {
    uvec3 c = uvec3(clamp(color_srgb, 0.0, 1.0) * 255.0 + 0.5);
    uint packed_color = (uint(enchant_frame & 255) << 24u) | (c.r << 16u) | (c.g << 8u) | c.b;
    imageStore(enchant_hand_img, ivec2(screen_x < 0.5 ? 0 : 1, 0), uvec4(packed_color));
}
#endif

uniform usampler2D enchant_hand_sampler;

vec3 read_enchant_glow(int slot) {
    uint v = texelFetch(enchant_hand_sampler, ivec2(slot, 0), 0).x;
    uint tag = v >> 24u;
    uint now = uint(enchant_frame & 255);
    if (v == 0u || (tag != now && tag != ((now + 255u) & 255u))) return vec3(0.0);
    vec3 c = vec3((v >> 16u) & 255u, (v >> 8u) & 255u, v & 255u) / 255.0;
    c = c * c; // to linear (approx.)
    return c / max(max(c.r, max(c.g, c.b)), 1e-3);
}

vec3 get_enchant_hand_lighting(vec3 scene_pos, float ao) {
    vec3 color = max(read_enchant_glow(0), read_enchant_glow(1));
    float r2 = dot(scene_pos, scene_pos) / max(ENCHANT_LIGHT_STRENGTH, 0.1);
    float falloff = pow(1.0 / (r2 + 1.0), 1.2);
    falloff *= mix(ao, 1.0, falloff * falloff);
    return color * (0.35 * blocklight_scale * ENCHANT_LIGHT_STRENGTH) * falloff;
}
#endif

#endif // INCLUDE_LIGHTING_ENCHANT_LIGHT

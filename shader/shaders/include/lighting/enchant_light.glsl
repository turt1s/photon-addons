#ifndef INCLUDE_LIGHTING_ENCHANT_LIGHT
#define INCLUDE_LIGHTING_ENCHANT_LIGHT

#if defined PROGRAM_GBUFFERS_HAND || defined PROGRAM_GBUFFERS_HAND_WATER || \
    defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_ENTITIES_TRANSLUCENT
// [Patch trim palette]
#include "/include/misc/trim_palette.glsl"
#endif
// [Patch enchant light] The hand programs store the colour of the Enchantment
// Outlines glow they draw (one slot per screen half = per hand). Lighting reads
// it this frame or the last one, so draw order doesn't matter.

uniform int enchant_frame;
uniform vec3 eyePosition; // [Patch r20]

#if defined ENCHANT_GLOW && defined ENCHANT_LIGHTS && (SELF_LIGHTS == 0 || SELF_LIGHTS == 2) && defined IS_IRIS
#define ENCHANT_LIGHTS_ACTIVE

#if defined PROGRAM_GBUFFERS_HAND || defined PROGRAM_GBUFFERS_HAND_WATER || defined PROGRAM_GBUFFERS_ENTITIES
writeonly uniform uimage2D enchant_hand_img;

// [Patch r59] a totem of undying gives its own warm gold light, with or without an
// outline from a resource pack (one colour for all its pixels, so nothing adds up)
#if defined EXTRA_GLOW && defined EXTRA_LIGHTS
#define TOTEM_LIGHT_ACTIVE
#endif
const vec3 totem_light_srgb = vec3(1.00, 0.82, 0.51);

void store_enchant_glow(vec3 color_srgb, float screen_x) {
#ifdef TOTEM_LIGHT_ACTIVE
    if (currentRenderedItemId == 10202) color_srgb = totem_light_srgb;
#endif
    uvec3 c = uvec3(clamp(color_srgb, 0.0, 1.0) * 255.0 + 0.5);
    uint packed_color = (c.r << 16u) | (c.g << 8u) | c.b;
    // x = frame + 1 (0 = never written), y = colour
    imageStore(enchant_hand_img, ivec2(screen_x < 0.5 ? 0 : 1, 0), uvec4(uint(enchant_frame) + 1u, packed_color, 0u, 0u));
}

#ifdef PROGRAM_GBUFFERS_ENTITIES
// [Patch r20] third person: only glow pixels of the item in your own hand
void store_enchant_glow_third_person(vec3 color_srgb, vec3 frag_scene_pos) {
    vec3 from_eye = frag_scene_pos + cameraPosition - eyePosition;
    if (length(from_eye.xz) > 1.2 || from_eye.y < -1.8 || from_eye.y > 0.6) return;
    // [Patch r33] dropped items (and glow item frames) near you are not in your hand
    if (entityId == 10100 || entityId == 10034) return;
    // [Patch r23] not worn armor (10199) and not a worn trim layer (10120-10130)
    if (currentRenderedItemId == 10199 || (10120 <= currentRenderedItemId && currentRenderedItemId <= 10130)) return;
    store_enchant_glow(color_srgb, currentRenderedItemId == 10202 ? 1.0 : 0.0); // [Patch r59] totem: second slot
}
#endif
#endif

uniform usampler2D enchant_hand_sampler;

vec3 read_enchant_glow(int slot) {
    uvec2 t = texelFetch(enchant_hand_sampler, ivec2(slot, 0), 0).xy;
    // [fix1] full frame number: only this frame's or last frame's glow counts
    uint now = uint(enchant_frame) + 1u;
    if (t.x == 0u || (t.x != now && t.x + 1u != now)) return vec3(0.0);
    uint v = t.y;
    vec3 c = vec3((v >> 16u) & 255u, (v >> 8u) & 255u, v & 255u) / 255.0;
    c = c * c; // to linear (approx.)
    return c / max(max(c.r, max(c.g, c.b)), 1e-3);
}

vec3 get_enchant_hand_lighting(vec3 scene_pos, float ao) {
    vec3 color = max(read_enchant_glow(0), read_enchant_glow(1));
    if (max_of(color) <= 0.0) return vec3(0.0); // [Patch r55] nothing glowing in your hands
    vec3 from_player = scene_pos + cameraPosition - eyePosition; // [Patch r20]
    float r2 = dot(from_player, from_player) / max(ENCHANT_LIGHT_STRENGTH, 0.1);
    float falloff = pow(1.0 / (r2 + 1.0), 1.2);
    falloff *= mix(ao, 1.0, falloff * falloff);
    return color * (0.35 * blocklight_scale * ENCHANT_LIGHT_STRENGTH) * falloff;
}
#endif

#endif // INCLUDE_LIGHTING_ENCHANT_LIGHT

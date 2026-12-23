/*
--------------------------------------------------------------------------------

  Photon Shader by SixthSurge

  program/gbuffers_all_solid:
  Handle terrain, entities, the hand, beacon beams and spider eyes

--------------------------------------------------------------------------------
*/

#include "/include/global.glsl"

layout(
    location = 0
) out vec4 gbuffer_data_0; // albedo, block ID, flat normal, light levels
layout(
    location = 1
) out vec4 gbuffer_data_1; // detailed normal, specular map (optional)

/* RENDERTARGETS: 1 */

#ifdef NORMAL_MAPPING
/* RENDERTARGETS: 1,2 */
#endif

#ifdef SPECULAR_MAPPING
/* RENDERTARGETS: 1,2 */
#endif

#if defined PROGRAM_GBUFFERS_ENTITIES && defined NAMETAG_FIX
// [Patch] Before MC 26.1 Photon draws translucent entities (and nametags) with
// this solid program. Nametag backgrounds write no depth, so over the sky the
// deferred pass draws sky over them. Flag them so c1 can draw them there.
layout(location = 2) out vec4 nametag_flag;

/* RENDERTARGETS: 1,2,18 */
#define NAMETAG_FIX_SOLID
#endif

in vec2 uv;
in vec2 light_levels;
in vec3 scene_pos;
in vec4 tint;

flat in uint material_mask;
flat in mat3 tbn;

#if defined POM
in vec2 atlas_tile_coord;
in vec3 tangent_pos;
flat in vec2 atlas_tile_offset;
flat in vec2 atlas_tile_scale;
#endif

#if defined PROGRAM_GBUFFERS_TERRAIN
in float vanilla_ao;
#endif

#if defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_HAND
in vec2 uv_local;
#endif

// ------------
//   Uniforms
// ------------

uniform sampler2D noisetex;

uniform sampler2D gtexture;

#if defined NORMAL_MAPPING || defined POM
uniform sampler2D normals;
#endif

#if defined SPECULAR_MAPPING || (defined ORE_GLOW && ORE_GLOW_SOURCE == 0 && defined PROGRAM_GBUFFERS_TERRAIN) // [Patch ores]
uniform sampler2D specular;
#endif

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;

uniform vec3 cameraPosition;

uniform float near;
uniform float far;

uniform int frameCounter;
#if defined PROGRAM_GBUFFERS_HAND || defined PROGRAM_GBUFFERS_ENTITIES
layout(r8) writeonly uniform image2D hand_mask_img; // [Patch r45/r46]
#if defined PROGRAM_GBUFFERS_ENTITIES && defined EDGE_HIGHLIGHT
layout(r8) writeonly uniform image2D item_mask_img; // [Patch r52]
#endif
#endif
uniform float frameTimeCounter;

uniform vec2 view_res;
uniform vec2 view_pixel_size;
uniform vec2 taa_offset;

uniform vec3 light_dir;

#if defined PROGRAM_GBUFFERS_ENTITIES
uniform int entityId;
uniform int currentRenderedItemId; // [Patch r56] always declared
uniform vec4 entityColor;
#endif

#if defined PROGRAM_GBUFFERS_PARTICLES
#define NO_NORMAL
#endif

#if defined PROGRAM_GBUFFERS_TERRAIN && defined POM
#include "/include/surface/parallax.glsl"
#endif

#ifdef DIRECTIONAL_LIGHTMAPS
#include "/include/lighting/directional_lightmaps.glsl"
#endif

#include "/include/misc/material_fix.glsl"
#include "/include/misc/material_masks.glsl"
#include "/include/lighting/colors/blocklight_color.glsl"
// [Patch enchant light]
#include "/include/lighting/enchant_light.glsl"
// [Patch r26] XP orb light
#include "/include/lighting/particle_light.glsl"
#include "/include/misc/extra_glow.glsl"
#include "/include/utility/color.glsl"
#include "/include/utility/dithering.glsl"
#include "/include/utility/encoding.glsl"
#include "/include/utility/fast_math.glsl"
#include "/include/utility/random.glsl"
#include "/include/utility/space_conversion.glsl"

#if defined PROGRAM_GBUFFERS_TERRAIN && defined POM
#define read_tex(x) textureGrad(x, parallax_uv, uv_gradient[0], uv_gradient[1])
#else
#define read_tex(x) texture(x, uv, lod_bias)
#endif

#if TEXTURE_FORMAT == TEXTURE_FORMAT_LAB
void decode_normal_map(vec3 normal_map, out vec3 normal, out float ao) {
    normal.xy = normal_map.xy * 2.0 - 1.0;
    normal.z = sqrt(clamp01(1.0 - dot(normal.xy, normal.xy)));
    ao = normal_map.z;
}
#elif TEXTURE_FORMAT == TEXTURE_FORMAT_OLD
void decode_normal_map(vec3 normal_map, out vec3 normal, out float ao) {
    normal = normal_map * 2.0 - 1.0;
    ao = length(normal);
    normal *= rcp(ao);
}
#endif

#if defined PROGRAM_GBUFFERS_BLOCK
vec3 draw_end_portal() {
    const int layer_count = 8; // Number of layers
    const float depth_scale = 0.33; // Apparent distance between layers
    const float depth_fade = 0.5; // How quickly the layers fade to black
    const float threshold =
        0.99; // Threshold for the "stars". Lower values mean more stars appear
    const float twinkle_speed = 0.4; // How fast the stars appear to twinkle
    const float twinkle_amount = 0.04; // How many twinkling stars appear
    const vec3 color0 = pow(vec3(0.80, 0.90, 0.99), vec3(2.2));
    const vec3 color1 = pow(vec3(0.75, 0.40, 0.93), vec3(2.2));
    const vec3 color2 = pow(vec3(0.20, 0.70, 0.90), vec3(2.2));

    vec3 screen_pos = vec3(
        gl_FragCoord.xy * view_pixel_size * rcp(taau_render_scale),
        gl_FragCoord.z
    );
    vec3 view_pos = screen_to_view_space(screen_pos, true);
    vec3 scene_pos = view_to_scene_space(view_pos);

    vec3 world_pos = scene_pos + cameraPosition;
    vec3 world_dir = normalize(scene_pos - gbufferModelViewInverse[3].xyz);

    // Get tangent-space position/direction without tangent/bitangent

    vec2 tangent_pos, tangent_dir;
    if (abs(tbn[2].x) > 0.5) {
        tangent_pos = world_pos.yz;
        tangent_dir = world_dir.yz / abs(world_dir.x + eps);
    } else if (abs(tbn[2].y) > 0.5) {
        tangent_pos = world_pos.xz;
        tangent_dir = world_dir.xz / abs(world_dir.y + eps);
    } else {
        tangent_pos = world_pos.xy;
        tangent_dir = world_dir.xy / abs(world_dir.z + eps);
    }

    vec3 result = vec3(0.0);

    for (int i = 0; i < layer_count; ++i) {
        // Random layer offset
        vec2 layer_offset = r2(i) * 512.0;

        // Make layers drift over time
        float angle = i * golden_angle;
        vec2 drift =
            0.033 * vec2(cos(angle), sin(angle)) * frameTimeCounter * r1(i);

        // Snap tangent_pos to a grid and calculate a seed for the RNG
        ivec2 grid_pos = ivec2((tangent_pos + drift) * 32.0 + layer_offset);
        uint seed = uint(80000 * grid_pos.y + grid_pos.x);

        // 4 random numbers for this grid cell
        vec4 random = rand_next_vec4(seed);

        // Twinkling animation
        float twinkle_offset = tau * random.w;
        random.x *= 1.0 -
            twinkle_amount *
                cos(frameTimeCounter * twinkle_speed + twinkle_offset);

        // Stomp all values below threshold to zero
        float intensity = pow8(linear_step(threshold, 1.0, random.x));

        // Blend between the 3 colors
        vec3 color = mix(color0, color1, random.y);
        color = mix(color, color2, random.z);

        // Fade away with depth
        float fade = exp2(-depth_fade * float(i));

        result += color * intensity *
            exp2(-3.0 * (1.0 - fade) * (1.0 - color)) * fade;

        // Step along the view ray
        tangent_pos +=
            tangent_dir * depth_scale * gbufferProjection[1][1] * rcp(1.37);

        if (random.x > threshold) {
            break;
        }
    }

    result *= 0.8;
    result = sqrt(result);
    result *= sqrt(result);

    return result;
}
#endif

const float lod_bias = log2(taau_render_scale);

void main() {
#if defined TAA && defined TAAU
    vec2 coord = gl_FragCoord.xy * view_pixel_size * rcp(taau_render_scale);
    if (clamp01(coord) != coord) {
        discard;
        return;
    }
#endif

    bool parallax_shadow = false;
    float dither = interleaved_gradient_noise(gl_FragCoord.xy, frameCounter);

#ifdef NAMETAG_FIX_SOLID
    nametag_flag = vec4(0.0);
#endif

#if defined PROGRAM_GBUFFERS_TERRAIN && defined POM
    float view_distance = length(tangent_pos);

    bool has_pom =
        view_distance < POM_DISTANCE; // Only calculate POM for close terrain
    has_pom = has_pom &&
        material_mask !=
            MATERIAL_LAVA; // Do not calculate POM for water or lava

    vec3 tangent_dir = -normalize(tangent_pos);
    mat2 uv_gradient = mat2(dFdx(uv), dFdy(uv));

    vec2 parallax_uv;

    if (has_pom) {
        float pom_depth;
        vec3 shadow_trace_pos;

        parallax_uv = get_parallax_uv(
            tangent_dir,
            uv_gradient,
            view_distance,
            dither,
            shadow_trace_pos,
            pom_depth
        );
#ifdef POM_SHADOW
        if (dot(tbn[2], light_dir) >= eps) {
            parallax_shadow = get_parallax_shadow(
                shadow_trace_pos,
                uv_gradient,
                view_distance,
                dither
            );
        } else {
            parallax_shadow = false;
        }
#endif
    } else {
        parallax_uv = uv;
        parallax_shadow = false;
    }
#endif

    //--//

    vec4 base_color = read_tex(gtexture) * tint;

#ifdef NAMETAG_FIX_SOLID
    // [Patch] Nametag background: in 1.21.11 it is a text "effect" quad that
    // samples the font's white texel with a black, partly transparent vertex
    // colour. (Black text would also match, which only paints it black.)
    if (max_of(tint.rgb) < 0.5 / 255.0 && tint.a >= 0.01 && base_color.a >= 0.01) {
        float tex_alpha = base_color.a / max(tint.a, 1e-3);
        base_color = vec4(
            0.0, 0.0, 0.0,
            tex_alpha * max(tint.a, NAMETAG_BG_MIN_OPACITY)
        );
        if (base_color.a >= 0.1) nametag_flag = vec4(0.0, 1.0, 0.0, 0.0);
    }
#endif

#ifdef NORMAL_MAPPING
    vec3 normal_map = read_tex(normals).xyz;
#endif
#ifdef SPECULAR_MAPPING
    vec4 specular_map = read_tex(specular);
#endif

#if defined PROGRAM_GBUFFERS_ENTITIES
    if (material_mask == MATERIAL_LIGHTNING_BOLT) {
        base_color = vec4(1.0);
    }
    if (base_color.a < 0.1 && material_mask != MATERIAL_BOAT) {
        discard;
        return;
    } // Save transparent quad in boats, which masks out water
#elif !defined PROGRAM_GBUFFERS_TERRAIN_SOLID
    if (base_color.a < 0.1) {
        discard;
        return;
    }
#endif

#if (defined PROGRAM_GBUFFERS_BLOCK || defined PROGRAM_GBUFFERS_ENTITIES || \
     defined PROGRAM_GBUFFERS_HAND) && \
    !(defined USE_SEPARATE_ENTITY_DRAWS && defined IS_IRIS)
#ifdef DITHERED_TRANSLUCENCY_FALLBACK
    // Dithered transparency for translucent objects rendered as solid
    float dither_pattern =
        r1(frameCounter,
           texelFetch(noisetex, ivec2(gl_FragCoord.xy) & 511, 0).z);
    if (base_color.a < dither_pattern) {
        discard;
        return;
    }
#endif
#endif

#ifdef WHITE_WORLD
    base_color.rgb = vec3(1.0);
#endif

#if defined PROGRAM_GBUFFERS_TERRAIN && defined VANILLA_AO
#if SHADER_AO != SHADER_AO_NONE
    const float vanilla_ao_strength = 0.9;
    const float vanilla_ao_lift = 0.5;
#else
    const float vanilla_ao_strength = 1.0;
    const float vanilla_ao_lift = 0.0;
#endif

    base_color.rgb *= lift(vanilla_ao, vanilla_ao_lift) * vanilla_ao_strength +
        (1.0 - vanilla_ao_strength);
#endif

#if defined PROGRAM_GBUFFERS_ENTITIES
    if (entityId != 10250) // [Patch r57] wind charges have no hurt flash (it painted them dark)
    base_color.rgb = mix(base_color.rgb, entityColor.rgb, entityColor.a);
#endif

#if defined PROGRAM_GBUFFERS_BLOCK
    // parallax end portal
    if (material_mask == MATERIAL_END_PORTAL) {
        base_color.rgb = draw_end_portal();
    }
#endif

#if defined PROGRAM_GBUFFERS_BEACONBEAM
    // Discard the translucent edge part of the beam
    if (base_color.a < 0.5) {
        discard;
    }
#endif

    vec2 adjusted_light_levels = light_levels;

#ifdef NORMAL_MAPPING
    vec3 normal;
    float material_ao;
    decode_normal_map(normal_map, normal, material_ao);

    normal = tbn * normal;
    // [Patch r42] never write a broken normal
    if (any(isnan(normal)) || any(isinf(normal)) || !(dot(normal, normal) > 0.01)) normal = tbn[2];
    else normal = normalize(normal);

    adjusted_light_levels *= mix(0.7, 1.0, material_ao);

#ifdef DIRECTIONAL_LIGHTMAPS
    adjusted_light_levels *= get_directional_lightmaps(scene_pos, normal);
#endif
#endif

#if defined NO_NORMAL
    // No normal vector => make one from screen-space partial derivatives
    vec3 particle_normal = normalize(cross(dFdx(scene_pos), dFdy(scene_pos)));
#define flat_normal particle_normal
#define detailed_normal particle_normal
#else
#define flat_normal tbn[2]
#define detailed_normal normal
#endif

#if defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_HAND
    uint new_material_mask = fix_material_mask();
    // [Patch r46] redstone dust item carries the redstone_wire block id (176): glow like r35
    if (new_material_mask == 176u) new_material_mask = 58u;
    if (new_material_mask == 81u) { // [Patch r34] coal ore item: plain
        new_material_mask = 0u;
#ifdef SPECULAR_MAPPING
        specular_map.a = 0.0;
#endif
    }
#if 1
    // [Patch r33] outline texels are always detected; Enchant Glow only adds glow + light
    // [Patch enchant] Enchantment Outlines glow texels have alpha 200
    vec4 glow_texel = textureLod(gtexture, uv, 0.0); // [Patch r55] read once
    float glow_tex_alpha = glow_texel.a * 255.0; // [Patch dropped lights] LOD 0
    // [Patch r19/r21, any setting] old Glowing Trim Items pack (alpha 200): exact trim colour -> trim
    if (abs(glow_tex_alpha - 200.0) < 0.5 && trim_palette_distance(glow_texel.rgb) < 1.5) glow_tex_alpha = 201.0;
    if (abs(glow_tex_alpha - 200.0) < 0.5) {
#ifdef ENCHANT_GLOW
        if (ENCHANT_GLOW_STRENGTH < 0.005) { discard; return; }
#endif
        new_material_mask = MATERIAL_ENCHANT_GLOW;
#ifdef PROGRAM_GBUFFERS_ENTITIES
        // [Patch enchant dropped] not in your hands -> dimmer glow
        new_material_mask = MATERIAL_ENCHANT_GLOW + 1u;
#endif
#if defined ENCHANT_LIGHTS_ACTIVE && defined PROGRAM_GBUFFERS_HAND
        store_enchant_glow(read_tex(gtexture).rgb, gl_FragCoord.x * view_pixel_size.x);
#endif
#if defined ENCHANT_LIGHTS_ACTIVE && defined PROGRAM_GBUFFERS_ENTITIES
        store_enchant_glow_third_person(glow_texel.rgb, scene_pos); // [Patch r20]
#endif
    }
#ifdef TRIM_GLOW
    // [Patch dropped lights] trim pixels on armor items (alpha 201) -> full trim glow
    if (abs(glow_tex_alpha - 201.0) < 0.5) {
        new_material_mask = 120u;
        // [Patch trim item colour] the trim pixel's own colour, not the mip blend
        base_color.rgb = glow_texel.rgb * tint.rgb;
#if defined ENCHANT_LIGHTS_ACTIVE && defined PROGRAM_GBUFFERS_HAND && defined TRIM_LIGHTS
        if (TRIM_GLOW_STRENGTH > 0.005) store_enchant_glow(trim_canonical_srgb(glow_texel.rgb), gl_FragCoord.x * view_pixel_size.x);
#endif
#if defined ENCHANT_LIGHTS_ACTIVE && defined PROGRAM_GBUFFERS_ENTITIES && defined TRIM_LIGHTS
        if (TRIM_GLOW_STRENGTH > 0.005) store_enchant_glow_third_person(trim_canonical_srgb(glow_texel.rgb), scene_pos); // [Patch r20]
#endif
    }
#endif
#endif
#if defined PROGRAM_GBUFFERS_ENTITIES
    // [Patch r27] XP orbs: vanilla flashes the tint green/yellow several times a
    // second. Use the texture's brightness with a slow green <-> yellow loop.
    // [Patch r31] glow amount from PvP Tweaks (blue 128..255), else full
    // [Patch r33] decoded whatever the glow toggles say; an orb is also known by
    // the PvP Tweaks marker on vanilla's alpha 128
    bool xp_marked = tint.b > 0.5 && abs(tint.a * 255.0 - 131.0) < 0.6 && entityId != 10100; // [Patch r34] exact marker
    bool is_xp_orb = (new_material_mask == 151u && (tint.b > 0.5 ? xp_marked || abs(tint.a * 255.0 - 128.0) < 0.6 : true)) || xp_marked;
    if (xp_marked) new_material_mask = 151u;
    float xp_glow = (is_xp_orb && tint.b > 0.5) ? clamp((tint.b * 255.0 - 128.0) / 127.0, 0.0, 1.0) : 1.0;
    if (is_xp_orb && tint.b > 0.5) base_color.b = read_tex(gtexture).b * 0.1; // marker is not a colour
    if (is_xp_orb && (XP_COLOR_CYCLE > 0.05 || tint.b > 0.5)) {
        float xp_luma = dot(textureLod(gtexture, uv, 0.0).rgb, vec3(0.299, 0.587, 0.114));
        // [Patch r32] own phase + speed per orb when PvP Tweaks sends them
        float xp_phase = tint.b > 0.5 ? tint.r * 6.2831853 : 0.0;
        float xp_period = max(XP_COLOR_CYCLE, 0.1) * (tint.b > 0.5 ? mix(0.75, 1.25, tint.g) : 1.0);
        float xp_wave = XP_COLOR_CYCLE > 0.05 ? 0.5 + 0.5 * sin(frameTimeCounter * (6.2831853 / xp_period) + xp_phase) : 0.5;
        base_color.rgb = clamp(1.25 * xp_luma * mix(vec3(0.50, 1.00, 0.12), vec3(1.00, 0.92, 0.15), xp_wave), 0.0, 1.0);
    }
#ifdef XP_GLOW
    if (is_xp_orb && xp_glow < 0.97) {
        new_material_mask = xp_glow < 0.03 ? 0u : 176u + uint(clamp(round(xp_glow * 15.0), 1.0, 14.0));
    }
#else
    if (is_xp_orb) new_material_mask = 0u; // [Patch r33] plain orb
#endif
#endif
#if defined PROGRAM_GBUFFERS_ENTITIES && defined TRIM_GLOW
    // [Patch r33] PvP Tweaks 1.0.7 marks each worn trim layer with its armor
    // slot: vertex colour (255, 255, 250 + slot). Off per piece = no glow.
    {
        float trim_b = tint.b * 255.0;
        if (tint.r > 0.996 && tint.g > 0.996 && trim_b > 249.5 && trim_b < 253.5) {
            const int[4] trim_piece_mode = int[4](TRIM_HELMET, TRIM_CHESTPLATE, TRIM_LEGGINGS, TRIM_BOOTS);
            base_color.b = min(base_color.b / tint.b, 1.0);
            if (120u <= new_material_mask && new_material_mask <= 130u && trim_piece_mode[int(trim_b - 249.5)] == 0) new_material_mask = 0u;
        }
    }
#endif
#if defined PARTICLE_LIGHT_STORE && defined PROGRAM_GBUFFERS_ENTITIES && defined EXTRA_GLOW && defined EXTRA_LIGHTS
    // [Patch r35] glowing projectiles in flight light the area while on screen
    {
        int s = extra_glow_slot_of_id(entityId);
        if (s >= 0 && ((int(gl_FragCoord.x) | int(gl_FragCoord.y)) & 1) == 0
            && extra_glow_has_light[s] && max_of(base_color.rgb) > extra_glow_threshold[s]) {
            store_particle_light(extra_glow_light_srgb[s], 1.0, scene_pos);
        }
        // end crystals: a subtle pink light
        if (entityId == 10047 && ((int(gl_FragCoord.x) | int(gl_FragCoord.y)) & 1) == 0 && max_of(base_color.rgb) > 0.5) {
            store_particle_light(vec3(1.0, 0.45, 0.9), 0.35, scene_pos);
        }
    }
#endif
#if defined PROGRAM_GBUFFERS_ENTITIES
    if (entityId == 10250) new_material_mask = 0u;
#endif
#if defined ENCHANT_LIGHTS_ACTIVE && defined TOTEM_LIGHT_ACTIVE
    // [Patch r59] totem of undying in your hand lights the area
#if defined PROGRAM_GBUFFERS_HAND
    if (currentRenderedItemId == 10202) store_enchant_glow(totem_light_srgb, gl_FragCoord.x * view_pixel_size.x);
#elif defined PROGRAM_GBUFFERS_ENTITIES
    if (currentRenderedItemId == 10202) store_enchant_glow_third_person(totem_light_srgb, scene_pos);
#endif
#endif
#if defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_HAND
    // [Patch r36] glowing items: test the full-resolution texel here (mip levels change
    // as the item bobs, which made the glow flicker) -> 224 + slot = glows fully
    if (is_extra_glow(new_material_mask)) {
        int s = extra_glow_slot(new_material_mask);
        if ((extra_glow_rule[s] == 0 || extra_glow_rule[s] == 3) && s != 24) { // [Patch r43] redstone: r35 way
            float lod0 = max_of(textureLod(gtexture, uv, 0.0).rgb * tint.rgb);
            new_material_mask = lod0 > extra_glow_threshold[s] + 0.1 ? 224u + uint(s) : 0u;
        }
    }
#endif
#if defined PARTICLE_LIGHT_STORE && defined PROGRAM_GBUFFERS_ENTITIES && defined XP_GLOW && defined XP_LIGHTS
    // [Patch r26] XP orbs light the area
    // [Patch r29] every orb pixel writes (orbs are tiny), lifted 0.3 blocks so an
    // orb on the floor lights the air above it, not the solid floor voxel
    if (is_xp_orb && xp_glow > 0.3) {
        store_particle_light(base_color.rgb, xp_glow, scene_pos + vec3(0.0, 0.3, 0.0));
    }
#endif
#define material_mask new_material_mask
#endif

#if defined PARTICLE_LIGHT_STORE && defined PROGRAM_GBUFFERS_BLOCK && defined EXTRA_GLOW && defined EXTRA_LIGHTS
    // [Patch r33] ender chests / conduits are block entities (not in the voxel
    // grid), so their glowing pixels write the particle light volume instead
    if (is_extra_glow(material_mask)) {
        int s = extra_glow_slot(material_mask);
        vec3 c = base_color.rgb;
        vec3 c_hsl = rgb_to_hsl(c);
        bool lit = extra_glow_rule[s] == 1 ? (isolate_hue(c_hsl, 170.0, 50.0) > 0.5 && c_hsl.y > 0.3 && c_hsl.z > 0.2) : max_of(c) > extra_glow_threshold[s];
        // [Patch r40] all lit pixels write one voxel: the block's own centre (fixed in the
        // world, so the light doesn't jump between voxels as you move)
        vec3 block_centre = floor(scene_pos + cameraPosition - 0.05 * flat_normal) + 0.5 - cameraPosition;
        vec3 light_srgb = extra_glow_light_srgb[s] * (s == 12 ? 0.12 : 1.0); // ender chest: very subtle
        if (extra_glow_has_light[s] && lit) store_particle_light(light_srgb, 1.0, block_centre);
    }
#endif

#if defined PROGRAM_GBUFFERS_TERRAIN
    // [Patch r35] dragon egg: slow breathing purple (about 7 s), as masks 208-223
    uint egg_material_mask = material_mask;
    if (material_mask == 169u) {
        float breath = 0.5 + 0.5 * sin(frameTimeCounter * (6.2831853 / 7.0));
        egg_material_mask = 208u + uint(round(breath * breath * 15.0));
    }
    if (material_mask == 176u) {
        // [Patch r37] redstone wire: vanilla red = power/15 * 0.6 + 0.4 (0.3 when off)
        float power = tint.r < 0.35 ? 0.0 : clamp((tint.r - 0.4) / 0.6, 0.0, 1.0);
        egg_material_mask = power < 0.01 ? 0u : 152u + uint(round(power * 7.0));
    }
#endif

#if defined PROGRAM_GBUFFERS_TERRAIN || defined PROGRAM_GBUFFERS_HAND || defined PROGRAM_GBUFFERS_ENTITIES // [Patch r53] held/dropped ore blocks too
    // [Patch ores] Ore blocks (81-91): keep the ore id only on pixels that
    // should glow, everything else is shaded like plain stone.
#ifdef PROGRAM_GBUFFERS_TERRAIN
    uint ore_material_mask = egg_material_mask; // [Patch r35]
#else
    uint ore_material_mask = material_mask; // [Patch r53]
#endif
    if (81u <= ore_material_mask && ore_material_mask < 92u) {
        bool ore_glows = false;
        // [Patch r54] test the full-detail texel at the un-jittered pixel centre, so speck
        // edges don't switch on and off with the TAA jitter / mip level
#if defined PROGRAM_GBUFFERS_TERRAIN && defined POM
        vec2 ore_uv0 = parallax_uv;
#else
        vec2 ore_uv0 = uv;
#endif
#ifdef TAAU
        vec2 ore_px = 0.5 * taa_offset * view_res;
#else
        vec2 ore_px = 0.33 * taa_offset * view_res;
#endif
        ore_uv0 += dFdx(ore_uv0) * ore_px.x + dFdy(ore_uv0) * ore_px.y;
#define ore_tex(x) textureLod(x, ore_uv0, 0.0)
#if defined ORE_GLOW && ORE_GLOW_SOURCE == 0 && (defined PROGRAM_GBUFFERS_TERRAIN || defined SPECULAR_MAPPING) // [Patch r53]
        // labPBR: specular alpha 1-254 = emissive
        float ore_emission = ore_tex(specular).a; // [Patch r54]
        ore_glows = ore_emission > 0.5 / 255.0 && ore_emission < 254.5 / 255.0;
#elif defined ORE_GLOW
        vec3 ore_color = ore_tex(gtexture).rgb; // [Patch r54]
        float ore_chroma = max_of(ore_color) - min_of(ore_color);
        float ore_luma = dot(ore_color, vec3(0.299, 0.587, 0.114));
        if (ore_material_mask == 81u) ore_glows = ore_luma < 0.22;      // coal: dark specks
        else if (ore_material_mask == 89u) ore_glows = ore_luma > 0.70; // quartz: white specks
        else ore_glows = ore_chroma > 0.16;
#endif
        if (ore_material_mask == 81u) ore_glows = false; // [Patch r33] coal never glows
        if (!ore_glows) {
            ore_material_mask = 0u;
#ifdef SPECULAR_MAPPING
            // [Patch r33] and the resource pack's own labPBR glow is switched off too
            specular_map.a = 0.0;
#endif
        }
    }
#undef material_mask // [Patch r53] held/dropped: may already be redefined above
#define material_mask ore_material_mask
#endif

#ifdef PROGRAM_GBUFFERS_HAND
    imageStore(hand_mask_img, ivec2(gl_FragCoord.xy), vec4(1.0)); // [Patch r45] held item pixel
#endif
#if defined PROGRAM_GBUFFERS_ENTITIES && defined EDGE_HIGHLIGHT
    // [Patch r46] other item models (dropped, held by others, in frames): no edge highlight
    if (entityId == 10100 || (currentRenderedItemId > 0 && currentRenderedItemId != 10199 && !(10120 <= currentRenderedItemId && currentRenderedItemId <= 10130)))
        imageStore(item_mask_img, ivec2(gl_FragCoord.xy), vec4(1.0)); // [Patch r52] own image
#endif
    gbuffer_data_0.x = pack_unorm_2x8(base_color.rg);
    gbuffer_data_0.y = pack_unorm_2x8(
        base_color.b,
        clamp01(float(material_mask) * rcp(255.0))
    );
    gbuffer_data_0.z = pack_unorm_2x8(encode_unit_vector(flat_normal));
    gbuffer_data_0.w =
        pack_unorm_2x8(dither_8bit(adjusted_light_levels, dither));

#ifdef NORMAL_MAPPING
    gbuffer_data_1.xy = encode_unit_vector(detailed_normal);
#endif

#ifdef SPECULAR_MAPPING
#if defined POM && defined POM_SHADOW
    // Pack parallax shadow in alpha component of specular map
    // Specular map alpha >= 0.5 => parallax shadow
    specular_map.a *= step(specular_map.a, 0.999);
    specular_map.a =
        clamp01(specular_map.a * 0.5 + 0.5 * float(parallax_shadow));
#endif

    gbuffer_data_1.z = pack_unorm_2x8(specular_map.xy);
    gbuffer_data_1.w = pack_unorm_2x8(specular_map.zw);
#else
#if defined POM && defined POM_SHADOW
    gbuffer_data_1.z = float(parallax_shadow);
#endif
#endif

#if defined PROGRAM_GBUFFERS_PARTICLES
    // Kill the little rain splash particles
    if (base_color.r < 0.29 && base_color.g < 0.45 && base_color.b > 0.75) {
        discard;
    }
#endif
}

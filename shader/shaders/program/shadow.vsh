/*
--------------------------------------------------------------------------------

  Photon Shader by SixthSurge

  program/shadow:
  Render shadow map

--------------------------------------------------------------------------------
*/

#include "/include/global.glsl"

out vec2 uv;

flat out uint material_mask;
flat out vec3 tint;

#ifdef WATER_CAUSTICS
out vec3 scene_pos;
#endif

// --------------
//   Attributes
// --------------

attribute vec3 at_midBlock;
attribute vec4 at_tangent;
attribute vec3 mc_Entity;
attribute vec2 mc_midTexCoord;

// ------------
//   Uniforms
// ------------

uniform sampler2D tex;
uniform sampler2D noisetex;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;

uniform mat4 shadowModelView;
uniform mat4 shadowModelViewInverse;

uniform vec3 cameraPosition;

uniform float near;
uniform float far;

uniform float frameTimeCounter;
uniform float rainStrength;
uniform float wetness;

uniform vec2 taa_offset;
uniform vec3 light_dir;

uniform float world_age;
uniform float time_sunrise;
uniform float time_noon;
uniform float time_sunset;
uniform float time_midnight;
uniform float biome_temperature;
uniform float biome_humidity;

#ifdef COLORED_LIGHTS
writeonly uniform uimage3D voxel_img;

uniform int renderStage;
#endif

// ------------
//   Includes
// ------------

#include "/include/lighting/shadows/distortion.glsl"
#include "/include/vertex/displacement.glsl"

#ifdef COLORED_LIGHTS
#include "/include/lighting/lpv/voxelization.glsl"
#endif

// [Patch trims] Worn armor trims emit light into Photon's colored light volume
#if defined PROGRAM_SHADOW_ENTITIES && defined COLORED_LIGHTS && \
    defined TRIM_GLOW && defined TRIM_LIGHTS && defined IS_IRIS
#define TRIM_LIGHTS_ACTIVE
uniform int currentRenderedItemId;
layout(r32ui) uniform uimage3D trim_light_img; // [Patch refl fix2]

uniform int entityId; // [Patch r23]
#define SHADOW_ENTITY_ID_DECLARED

void voxelize_trim_light() {
    if (entityId == 10100) return; // [Patch r23] item entities: dropped-item path only
    int trim = currentRenderedItemId - 10120;
    if (trim < 0 || trim > 10) return;
    // [Patch r33] per armor piece (PvP Tweaks 1.0.7 marks the slot in blue)
    float trim_b = gl_Color.b * 255.0;
    if (gl_Color.r > 0.996 && gl_Color.g > 0.996 && trim_b > 249.5 && trim_b < 253.5) {
        const int[4] trim_piece_mode = int[4](TRIM_HELMET, TRIM_CHESTPLATE, TRIM_LEGGINGS, TRIM_BOOTS);
        if (trim_piece_mode[int(trim_b - 249.5)] < 2) return;
    }

    // Existing light colours (light_colors.glsl index + 32), per trim material:
    // quartz, iron, netherite, redstone, copper, gold, emerald, diamond, lapis,
    // amethyst, resin
    const uint[11] trim_light_id = uint[11](
        33u, 33u, 34u, 38u, 49u, 36u, 52u, 43u, 43u, 55u, 40u
    );

    vec3 view_pos = transform(gl_ModelViewMatrix, gl_Vertex.xyz);
    vec3 scene_pos = transform(shadowModelViewInverse, view_pos);

    // [Patch refl] Armor vertices sit on box faces, often exactly on a block
    // boundary (boots on the floor). Rounding then flips them between voxels
    // from frame to frame, and next to another armor stand the two lights
    // overwrite each other, so the light flickers. Step 0.2 blocks inward
    // along the face normal so each vertex lands inside its own armor.
    vec3 normal_view = normalize(gl_NormalMatrix * gl_Normal);
    vec3 normal_scene = mat3(shadowModelViewInverse) * normal_view;
    scene_pos -= 0.2 * normal_scene;

    vec3 voxel_pos = scene_to_voxel_space(scene_pos);

    // [Patch refl fix1] Only vertices near the middle of their block column
    // light it. Armor that pokes a little into the next block (sleeves of an
    // armor stand standing beside another one) would otherwise overwrite the
    // neighbour's light in a different order each frame.
    if (any(greaterThan(abs(fract(voxel_pos.xz) - 0.5), vec2(0.35)))) return;

#if SELF_LIGHTS >= 2
    // [Patch enchant light] skip trims on your own body (close around your eyes)
    vec3 from_eye = scene_pos + cameraPosition - eyePosition;
    if (length(from_eye.xz) < 0.7 && from_eye.y > -2.1 && from_eye.y < 0.6) return;
#endif

    if (is_inside_voxel_volume(voxel_pos)) {
        // [Patch refl fix2] Separate volume + atomic max: when two armor
        // stands share a block, the same light wins every frame instead of
        // whichever stand happened to draw last. The floodfill reads it.
        imageAtomicMax(trim_light_img, ivec3(voxel_pos), 200u + uint(trim)); // [Patch r34] colour from the trim palette
    }
}
#endif

// [Patch enchant dropped] Dropped enchanted items light the colored light volume
#if defined PROGRAM_SHADOW_ENTITIES && defined COLORED_LIGHTS && \
    defined ENCHANT_GLOW && defined DROPPED_GLOW_LIGHTS && defined IS_IRIS
#define DROPPED_GLOW_LIGHTS_ACTIVE
uniform sampler2D gtexture;
#ifndef SHADOW_ENTITY_ID_DECLARED
uniform int entityId;
#endif
uniform ivec2 atlasSize; // [Patch refl fix3]
#ifndef TRIM_LIGHTS_ACTIVE
uniform int currentRenderedItemId;
#endif
#include "/include/lighting/lpv/light_colors.glsl"
// [Patch trim palette]
#include "/include/misc/trim_palette.glsl"

void voxelize_dropped_glow() {
    // item entities only (entity.properties) [Patch r59] + totems in someone's hand
    bool held_totem = entityId != 10100 && currentRenderedItemId == 10202;
    if (entityId != 10100 && !held_totem) return;

    // [Patch dropped lights] candidate dim colours (sRGB), index i -> voxel id 92 + i
    const vec3[17] glow_srgb = vec3[17](
        vec3(255, 215, 255), vec3(80, 205, 255), vec3(255, 225, 60), vec3(255, 50, 50),
        vec3(235, 245, 255), vec3(50, 255, 90), vec3(255, 130, 20), vec3(60, 225, 255),
        vec3(200, 255, 245), vec3(40, 255, 190), vec3(160, 85, 255), vec3(140, 255, 60),
        vec3(255, 60, 140), vec3(30, 140, 255), vec3(60, 255, 150), vec3(245, 255, 160),
        vec3(255, 196, 150)
    );
    // trim materials (sRGB) -> existing full-strength trim lights (voxel ids)
    const vec3[11] trim_srgb = vec3[11](
        vec3(227, 212, 198), vec3(225, 225, 225), vec3(90, 80, 80), vec3(189, 32, 8),
        vec3(180, 104, 77), vec3(222, 177, 45), vec3(17, 160, 54), vec3(110, 236, 210),
        vec3(65, 110, 171), vec3(154, 92, 198), vec3(230, 120, 25)
    );
    const uint[11] trim_light = uint[11](33u, 33u, 34u, 38u, 49u, 36u, 52u, 43u, 43u, 55u, 40u);

    uint light_id = 0u;
    bool found_trim = false; // [Patch trim palette]

    // Light-emitting items (torches, glowstone, lanterns...): dim light in their colour
    if ((10032 <= currentRenderedItemId && currentRenderedItemId < 10064) || (10160 <= currentRenderedItemId && currentRenderedItemId < 10176) || (10192 <= currentRenderedItemId && currentRenderedItemId < 10208)) {
        vec3 lc = light_color[currentRenderedItemId < 10064 ? currentRenderedItemId - 10032 : currentRenderedItemId < 10176 ? currentRenderedItemId - 10160 + 72 : currentRenderedItemId - 10192 + 88]; // [Patch r35]
        float m = max(lc.r, max(lc.g, lc.b));
        if (m > 0.0) {
            vec3 c = sqrt(clamp(lc / m, 0.0, 1.0)) * 255.0;
            float best_d = 1e9;
            for (uint i = 0u; i < 17u; ++i) {
                vec3 d = c - glow_srgb[i]; float dd = dot(d, d);
                if (dd < best_d) { best_d = dd; light_id = 92u + i; }
            }
        }
    }

    if (held_totem && light_id == 0u) return; // [Patch r59] its light is off
    if (light_id == 0u) {
        // Glow pixels: alpha 200 = Enchantment Outlines (dim), 201 = trim (full trim light).
        // Search the whole face (corner = this vertex, centre = mc_midTexCoord).
        vec2 half_size = uv - mc_midTexCoord;
        vec4 found = vec4(0.0); float found_a = 0.0;
        for (int y = 0; y < 6 && found_a != 201.0; ++y) { // [Patch r23] whole face
            for (int x = 0; x < 6; ++x) {
                vec2 f = (vec2(x, y) + 0.5) / 6.0 * 2.0 - 1.0;
                vec4 t = textureLod(gtexture, mc_midTexCoord + f * half_size, 0.0);
                float a = t.a * 255.0;
                // [Patch r19/r21, any setting] old trim pack: alpha 200 with an exact trim colour
                if (abs(a - 200.0) < 0.5 && trim_palette_distance(t.rgb) < 1.5) a = 201.0;
                if (abs(a - 200.0) < 0.5 && currentRenderedItemId == 10199) a = 201.0; // [Patch r23] armor item
                if (abs(a - 201.0) < 0.5) { found = t; found_a = 201.0; break; }
                if (abs(a - 200.0) < 0.5 && found_a == 0.0) { found = t; found_a = 200.0; }
            }
        }
        if (found_a == 0.0) return;
        vec3 c = found.rgb * 255.0;
        float best_d = 1e9;
        if (found_a == 201.0) {
#ifndef TRIM_GLOW
            return;
#endif
            found_trim = true;
#ifndef TRIM_LIGHTS
            return; // [Patch r19] Trims Emit Light off
#endif
            // [Patch trim palette] every shade of a trim maps to the same light
            light_id = 200u + trim_material_from_srgb(found.rgb); // [Patch r34]
        } else {
            for (uint i = 0u; i < 16u; ++i) {
                vec3 d = c - glow_srgb[i]; float dd = dot(d, d);
                if (dd < best_d) { best_d = dd; light_id = 92u + i; }
            }
        }
    }

    vec3 view_pos = transform(gl_ModelViewMatrix, gl_Vertex.xyz);
    vec3 scene_pos = transform(shadowModelViewInverse, view_pos);

    if (held_totem) {
        // [Patch r59] your own totem uses the hand light instead
        vec3 from_eye = scene_pos + cameraPosition - eyePosition;
        if (length(from_eye.xz) < 1.2 && from_eye.y > -1.8 && from_eye.y < 0.6) return;
    }

    if (found_trim) {
        // [Patch refl fix3] Armor items are flat sprite models. Only the big front/back
        // quads (full sprite) are used: from the corner this vertex is, step back to
        // the sprite centre (ground items are 0.5 blocks wide). The thin 1-pixel edge
        // quads are skipped. Every vertex then lights the same voxel however the
        // item spins or bobs.
        vec2 du_px = abs(uv - mc_midTexCoord) * vec2(atlasSize);
        if (min(du_px.x, du_px.y) < 3.0 || abs(du_px.x - du_px.y) > 0.5) return;
        vec3 n_scene = normalize(mat3(shadowModelViewInverse) * (gl_NormalMatrix * gl_Normal));
        vec3 t_scene = normalize(mat3(shadowModelViewInverse) * (gl_NormalMatrix * at_tangent.xyz));
        // Dropped items stand upright, so texture v runs straight down the world.
        vec2 corner = sign(uv - mc_midTexCoord);
        scene_pos -= 0.25 * corner.x * t_scene;
        scene_pos.y += 0.25 * corner.y;
    }

    if (held_totem) light_id = 125u; // [Patch r59] softer gold, set in floodfill.glsl

    vec3 voxel_pos = scene_to_voxel_space(scene_pos);

    if (is_inside_voxel_volume(voxel_pos)) {
        // +128 = transparent light source (does not block other light)
#ifdef TRIM_LIGHTS_ACTIVE
        // [Patch trim palette] trim lights: atomic max in the trim volume, so the
        // same light wins every frame whatever order the vertices run in
        if (found_trim) {
            imageAtomicMax(trim_light_img, ivec3(voxel_pos), light_id);
            return;
        }
#endif
        imageStore(voxel_img, ivec3(voxel_pos), uvec4(light_id + 128u, 0u, 0u, 0u));
    }
}
#endif

void main() {
    uv = gl_MultiTexCoord0.xy;
    material_mask = uint(mc_Entity.x - 10000.0);
    tint = gl_Color.rgb;

#if defined COLORED_LIGHTS && !defined PROGRAM_SHADOW_ENTITIES
    update_voxel_map(material_mask);
#endif

#ifdef DROPPED_GLOW_LIGHTS_ACTIVE
    voxelize_dropped_glow();
#if !defined ENTITY_SHADOWS && !defined TRIM_LIGHTS_ACTIVE
    // [Patch enchant dropped] entities are only in the shadow pass for these lights
    gl_Position = vec4(-1.0);
    return;
#endif
#endif

#ifdef TRIM_LIGHTS_ACTIVE
    voxelize_trim_light();
#ifndef ENTITY_SHADOWS
    // [Patch trims] entities are only in the shadow pass for trim lights
    gl_Position = vec4(-1.0);
    return;
#endif
#endif

#if defined WORLD_NETHER
    // No shadows, discard vertices now
    gl_Position = vec4(-1.0);
    return;
#endif

    bool is_top_vertex = uv.y < mc_midTexCoord.y;

    vec3 pos = transform(gl_ModelViewMatrix, gl_Vertex.xyz);

#if !defined PROGRAM_SHADOW_ENTITIES
    // Animations
    pos = transform(shadowModelViewInverse, pos);
    pos = pos + cameraPosition;
    pos = animate_vertex(
        pos,
        is_top_vertex,
        clamp01(rcp(240.0) * gl_MultiTexCoord1.y),
        material_mask
    );
    pos = pos - cameraPosition;

#ifdef WATER_CAUSTICS
    scene_pos = pos;
#endif

    pos = transform(shadowModelView, pos);
    ;
#endif

    vec3 shadow_clip_pos = project_ortho(gl_ProjectionMatrix, pos);
    shadow_clip_pos = distort_shadow_space(shadow_clip_pos);

    gl_Position = vec4(shadow_clip_pos, 1.0);
}

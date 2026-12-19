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

void voxelize_trim_light() {
    int trim = currentRenderedItemId - 10120;
    if (trim < 0 || trim > 10) return;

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

#ifndef SELF_LIGHTS
    // [Patch enchant light] skip trims on your own body (close around your eyes)
    vec3 from_eye = scene_pos + cameraPosition - eyePosition;
    if (length(from_eye.xz) < 0.7 && from_eye.y > -2.1 && from_eye.y < 0.6) return;
#endif

    if (is_inside_voxel_volume(voxel_pos)) {
        // +128 = transparent light source (does not block other light)
        imageStore(
            voxel_img,
            ivec3(voxel_pos),
            uvec4(trim_light_id[trim] + 128u, 0u, 0u, 0u)
        );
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

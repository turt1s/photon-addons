#if !defined INCLUDE_LIGHTING_PARTICLE_LIGHT
#define INCLUDE_LIGHTING_PARTICLE_LIGHT

// [Patch r25 particles] glowing particles (and [Patch r26] XP orbs) write their
// colour into particle_light_img; the floodfill reads and clears it next frame.
#if defined PARTICLE_LIGHTS_ACTIVE && (defined PROGRAM_GBUFFERS_TEXTURED || defined PROGRAM_GBUFFERS_ENTITIES || defined PROGRAM_GBUFFERS_BLOCK)
#define PARTICLE_LIGHT_STORE
#include "/include/lighting/lpv/voxelization.glsl"
layout(r32ui) uniform uimage3D particle_light_img;
layout(r32ui) uniform uimage3D particle_light_img_b; // [Patch r30] odd frames

void store_particle_light(vec3 color_srgb, float alpha, vec3 scene_pos) {
    float peak = max(color_srgb.r, max(color_srgb.g, color_srgb.b));
    if (peak < 0.05 || alpha < 0.3) return;
    vec3 voxel_pos = scene_to_voxel_space(scene_pos);
    if (!is_inside_voxel_volume(voxel_pos)) return;
    uvec3 c = uvec3(clamp(color_srgb / peak, 0.0, 1.0) * 255.0 + 0.5);
    uint level = uint(clamp(peak * alpha, 0.0, 1.0) * 255.0 + 0.5);
    // brightness in the top byte: the brightest particle in a voxel wins
    uint packed_light = (level << 24u) | (c.r << 16u) | (c.g << 8u) | c.b;
    ivec3 p = ivec3(voxel_pos);
    // cheap read first, so crowded voxels skip the atomic
    // [Patch r30] even frames -> particle_light_img, odd frames -> _b
    if ((frameCounter & 1) == 0) {
        if (imageLoad(particle_light_img, p).x >= packed_light) return;
        imageAtomicMax(particle_light_img, p, packed_light);
    } else {
        if (imageLoad(particle_light_img_b, p).x >= packed_light) return;
        imageAtomicMax(particle_light_img_b, p, packed_light);
    }
}
#endif

#endif

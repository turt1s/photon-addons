/*
--------------------------------------------------------------------------------

  Photon Shader by SixthSurge

  program/lpv/floodfill.csh:
  Perform floodfill iteration

--------------------------------------------------------------------------------
*/

#include "/include/global.glsl"

// [Patch r55] compact 4x4x2 groups instead of rows of 32: neighbouring voxels share texture reads
layout(local_size_x = 4, local_size_y = 4, local_size_z = 2) in;

#if VOXEL_VOLUME_SIZE == 64
const ivec3 workGroups = ivec3(16, 16, 32);
#elif VOXEL_VOLUME_SIZE == 96
const ivec3 workGroups = ivec3(24, 24, 48);
#elif VOXEL_VOLUME_SIZE == 128
const ivec3 workGroups = ivec3(32, 32, 64);
#elif VOXEL_VOLUME_SIZE == 256
const ivec3 workGroups = ivec3(64, 64, 128);
#elif VOXEL_VOLUME_SIZE == 512
const ivec3 workGroups = ivec3(128, 128, 256);
#endif

writeonly uniform image3D light_img_a;
writeonly uniform image3D light_img_b;

uniform sampler3D light_sampler_a;
uniform sampler3D light_sampler_b;

uniform usampler3D voxel_sampler;
#if defined TRIM_GLOW && defined TRIM_LIGHTS
uniform usampler3D trim_light_sampler; // [Patch refl fix2]
#endif
uniform sampler2D light_data_sampler;
#ifdef PARTICLE_LIGHTS_ACTIVE
layout(r32ui) uniform uimage3D particle_light_img; // [Patch r25 particles]
layout(r32ui) uniform uimage3D particle_light_img_b; // [Patch r30]
#endif

uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferPreviousModelView;

uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;

uniform int frameCounter;
uniform float frameTimeCounter; // [Patch r36]

#include "/include/lighting/lpv/floodfill.glsl"

void main() {
    if ((frameCounter & 1) == 0) {
        update_lpv(light_img_a, light_sampler_b);
    } else {
        update_lpv(light_img_b, light_sampler_a);
    }
}

#ifndef COLORED_LIGHTS
#error "This program should be disabled if colored lights are disabled"
#endif

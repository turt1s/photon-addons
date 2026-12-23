#if !defined INCLUDE_LIGHTING_LPV_FLOODFILL
#define INCLUDE_LIGHTING_LPV_FLOODFILL

#include "voxelization.glsl"
#include "/include/misc/trim_palette.glsl"

// [Patch ores] Ore blocks (81-91) also emit light
bool is_ore_emitter(uint block_id) {
#ifdef ORE_LIGHTS
    return 82u <= block_id && block_id < 92u; // [Patch r33] coal (81) never lights
#else
    return false;
#endif
}

// [Patch enchant dropped] dropped enchanted items (written from shadow_entities)
bool is_dropped_glow_emitter(uint block_id) { return 92u <= block_id && block_id < 109u; } // [Patch dropped lights] +108

bool is_extra_emitter(uint block_id) { return 109u <= block_id && block_id < 125u; } // [Patch r33]
bool is_emitter(uint block_id) { return (32u <= block_id && block_id < 64u) || is_ore_emitter(block_id) || is_dropped_glow_emitter(block_id) || is_extra_emitter(block_id); }

bool is_translucent(uint block_id) { return 64u <= block_id && block_id < 80u; }

vec3 get_emitted_light(uint block_id) {
    if (is_emitter(block_id)) {
        int index = is_extra_emitter(block_id) ? int(block_id) - 109 + 72 : is_dropped_glow_emitter(block_id) ? int(block_id) - 92 + 48 : is_ore_emitter(block_id) ? int(block_id) - 81 + 32 : int(block_id) - 32; // [Patch ores] [Patch enchant dropped]
        return texelFetch(light_data_sampler, ivec2(index, 0), 0)
            .rgb;
    } else {
        return vec3(0.0);
    }
}

vec3 get_tint(uint block_id, bool is_transparent) {
    if (is_translucent(block_id)) {
        return texelFetch(light_data_sampler, ivec2(int(block_id) - 64, 1), 0)
            .rgb;
    } else {
        return vec3(is_transparent);
    }
}

ivec3 clamp_to_voxel_volume(ivec3 pos) {
    return clamp(pos, ivec3(0), voxel_volume_size - 1);
}

vec3 gather_light(sampler3D light_sampler, ivec3 pos) {
    const ivec3[6] face_offsets = ivec3[6](
        ivec3(1, 0, 0),
        ivec3(0, 1, 0),
        ivec3(0, 0, 1),
        ivec3(-1, 0, 0),
        ivec3(0, -1, 0),
        ivec3(0, 0, -1)
    );

    if (clamp_to_voxel_volume(pos) != pos) {
        return vec3(0.0);
    }

    const float center_weight = 1.05;

    return (texelFetch(light_sampler, pos, 0).rgb * center_weight +
            texelFetch(
                light_sampler,
                clamp_to_voxel_volume(pos + face_offsets[0]),
                0
            )
                .xyz +
            texelFetch(
                light_sampler,
                clamp_to_voxel_volume(pos + face_offsets[1]),
                0
            )
                .xyz +
            texelFetch(
                light_sampler,
                clamp_to_voxel_volume(pos + face_offsets[2]),
                0
            )
                .xyz +
            texelFetch(
                light_sampler,
                clamp_to_voxel_volume(pos + face_offsets[3]),
                0
            )
                .xyz +
            texelFetch(
                light_sampler,
                clamp_to_voxel_volume(pos + face_offsets[4]),
                0
            )
                .xyz +
            texelFetch(
                light_sampler,
                clamp_to_voxel_volume(pos + face_offsets[5]),
                0
            )
                .xyz) *
        rcp(7.0 * center_weight);
}

void update_lpv(writeonly image3D light_img, sampler3D light_sampler) {
    vec3 current_center =
        get_voxel_volume_center(gbufferModelViewInverse[2].xyz);
    vec3 previous_center = get_voxel_volume_center(vec3(
        gbufferPreviousModelView[0].z,
        gbufferPreviousModelView[1].z,
        gbufferPreviousModelView[2].z
    ));

    ivec3 pos = ivec3(gl_GlobalInvocationID);
    ivec3 previous_pos = ivec3(
        vec3(pos) - floor(previousCameraPosition) + floor(cameraPosition) -
        current_center + previous_center
    );

    uint block_id = texelFetch(voxel_sampler, pos, 0).x;
    bool from_trim = false; // [Patch r24]
#if defined TRIM_GLOW && defined TRIM_LIGHTS && defined IS_IRIS
    // [Patch refl fix2] Armor trim lights (own volume) in empty/see-through voxels
    uint trim_light = 0u;
    if (block_id == 0u || block_id >= 128u) trim_light = texelFetch(trim_light_sampler, pos, 0).x; // [Patch r55]
    if (trim_light != 0u) {
        block_id = trim_light >= 200u ? 128u : trim_light + 128u; // [Patch r34]
        from_trim = true;
    }
#endif
    bool transparent = block_id == 0u || block_id >= 128u;
    block_id = block_id & 127;
    // [Patch r55] solid blocks have a tint of 0, so the light around them isn't needed
    bool lets_light_in = transparent || is_translucent(block_id);
    vec3 light_avg = lets_light_in ? gather_light(light_sampler, previous_pos) : vec3(0.0);
    vec3 emitted_light = sqr(get_emitted_light(block_id));
    // [Patch r59] totem in another player's hand (it spans a few voxels, so each is dim)
    if (block_id == 125u) emitted_light = sqr(vec3(1.00, 0.68, 0.26) * 1.1 * DROPPED_GLOW_LIGHT_STRENGTH * EXTRA_LIGHT_SCALE);
    if (block_id == 118u) { // [Patch r36] dragon egg: light breathes with its specks
        float breath = 0.5 + 0.5 * sin(frameTimeCounter * (6.2831853 / 7.0));
        emitted_light *= 4.0 * breath * breath * breath * breath;
    }
#ifdef TRIM_GLOW
    if (from_trim) emitted_light *= TRIM_GLOW_STRENGTH; // [Patch r24] Trim Glow Brightness
#if defined TRIM_LIGHTS && defined IS_IRIS
    if (from_trim && trim_light >= 200u) {
        // [Patch r34] same colour as the held trim light; brightness as before
        const uint[11] trim_old_id = uint[11](33u, 33u, 34u, 38u, 49u, 36u, 52u, 43u, 43u, 55u, 40u);
        uint t = min(trim_light - 200u, 10u);
        float mag = max_of(get_emitted_light(trim_old_id[t]));
        vec3 c = trim_material_srgb(t);
        c /= max(max_of(c), 1e-3);
        emitted_light = sqr(c * mag) * TRIM_GLOW_STRENGTH;
    }
#endif
#endif
#ifdef PARTICLE_LIGHTS_ACTIVE
    // [Patch r25 particles] light written by glowing particles last frame;
    // read and clear in one go
    // [Patch r30] last frame wrote the other volume, in last frame's voxel grid:
    // read it at this voxel's previous position, then clear the volume that
    // this frame's gbuffers will write
    uint particle_light = 0u;
    bool even_frame = (frameCounter & 1) == 0;
    if (transparent && clamp_to_voxel_volume(previous_pos) == previous_pos) { // [Patch r55] only used there
        particle_light = even_frame ? imageLoad(particle_light_img_b, previous_pos).x
                                    : imageLoad(particle_light_img, previous_pos).x;
    }
    if (even_frame) imageStore(particle_light_img, pos, uvec4(0u));
    else imageStore(particle_light_img_b, pos, uvec4(0u));
    if (particle_light != 0u) {
        vec3 c = vec3(uvec3(particle_light >> 16u, particle_light >> 8u, particle_light) & 255u) * rcp(255.0);
        float level = float(particle_light >> 24u) * rcp(127.5); // [Patch r50] up to 2.0
        emitted_light += sqr(c * c * (2.0 * PARTICLE_LIGHT_STRENGTH * level));
    }
#endif
    vec3 tint = sqr(get_tint(block_id, transparent));

    vec3 light = emitted_light + light_avg * tint;

    imageStore(light_img, pos, vec4(light, 0.0));
}

#endif // INCLUDE_LIGHTING_LPV_FLOODFILL

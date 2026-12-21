#ifndef INCLUDE_LIGHTING_HANDHELD_LIGHTING
#define INCLUDE_LIGHTING_HANDHELD_LIGHTING

#if defined COLORED_LIGHTS && !defined LIGHT_DATA_SAMPLER_DECLARED
#define LIGHT_DATA_SAMPLER_DECLARED
uniform sampler2D light_data_sampler;
#endif

#ifdef IS_IRIS
uniform vec3 relativeEyePosition;
#endif

uniform int heldItemId;
uniform int heldItemId2;
uniform int heldBlockLightValue;
uniform int heldBlockLightValue2;

vec3 get_handheld_light_color(int held_item_id, int held_item_light_value) {
#ifdef COLORED_LIGHTS
    bool is_emitter = 10032 <= held_item_id && held_item_id < 10064;
    // [Patch r33] more glowing items (light table 72-87)
    if (10160 <= held_item_id && held_item_id < 10176) {
        return texelFetch(light_data_sampler, ivec2(held_item_id - 10160 + 72, 0), 0).rgb;
    }
    if (10192 <= held_item_id && held_item_id < 10208) { // [Patch r35]
        return texelFetch(light_data_sampler, ivec2(held_item_id - 10192 + 88, 0), 0).rgb;
    }

    if (is_emitter) {
        return texelFetch(
                   light_data_sampler,
                   ivec2(int(held_item_id) - 10032, 0),
                   0
        )
            .rgb;
    } else {
        return vec3(0.0);
    }
#else
    return (blocklight_color * blocklight_scale * rcp(15.0)) *
        held_item_light_value;
#endif
}

float get_handheld_light_falloff(vec3 scene_pos, float ao) {
    float falloff = lift(rcp(dot(scene_pos, scene_pos) + 1.0), 1.2);
    return falloff * mix(ao, 1.0, falloff * falloff) *
        HANDHELD_LIGHTING_INTENSITY;
}

vec3 get_handheld_lighting(vec3 scene_pos, float ao) {
#ifdef IS_IRIS
    // Center light on player rather than camera
    scene_pos += relativeEyePosition;
#endif

    vec3 light_color =
        max(get_handheld_light_color(heldItemId, heldBlockLightValue),
            get_handheld_light_color(heldItemId2, heldBlockLightValue2));

#if DEBUG_GLOW_LIGHTS == 1
    light_color = vec3(max_of(light_color)) * vec3(1.0, 0.0, 1.0); // [Patch r22] magenta
#endif
    float falloff = get_handheld_light_falloff(scene_pos, ao);

    return light_color * falloff;
}

#endif // INCLUDE_LIGHTING_HANDHELD_LIGHTING

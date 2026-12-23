/*
--------------------------------------------------------------------------------

  Photon Shader by SixthSurge

  program/gbuffers_armor_glint:
  Handle enchantment glint

--------------------------------------------------------------------------------
*/

#include "/include/global.glsl"

layout(location = 0) out vec4 frag_color;

#if MC_VERSION >= 260100
/* RENDERTARGETS: 13 */
#else
/* RENDERTARGETS: 3 */
#endif

in vec2 uv;

// ------------
//   Uniforms
// ------------

uniform sampler2D gtexture;

uniform vec2 taa_offset;
uniform vec2 view_pixel_size;
uniform float near;
uniform float far;
layout(r8) writeonly uniform image2D glint_hand_img; // [Patch r52]

const float lod_bias = log2(taau_render_scale);

#include "/include/utility/color.glsl"

void main() {
#if defined TAA && defined TAAU
    vec2 coord = gl_FragCoord.xy * view_pixel_size * rcp(taau_render_scale);
    if (clamp01(coord) != coord) {
        discard;
    }
#endif

    vec3 armor_glint = texture(gtexture, uv, lod_bias).rgb;
    { // [Patch r52] glint on held items (close to the camera)
        float z_ndc = gl_FragCoord.z * 2.0 - 1.0;
        float dist = 2.0 * near * far / (far + near - z_ndc * (far - near));
        if (dist < 1.5) imageStore(glint_hand_img, ivec2(gl_FragCoord.xy), vec4(1.0));
    }

#if defined IS_IRIS
    // New overlay handling
    frag_color.rgb = (srgb_eotf_inv(armor_glint) * rec709_to_working_color) *
        ENCHANTMENT_GLINT_BRIGHTNESS;
    frag_color.a = 0.0;
#else
    // Old overlay handling
    // alpha of 0 <=> enchantment glint
    frag_color.rgb = armor_glint;
    frag_color.a = 0.0 / 255.0;
#endif
}
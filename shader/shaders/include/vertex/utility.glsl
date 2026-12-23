#if !defined INCLUDE_VERTEX_UTILITY
#define INCLUDE_VERTEX_UTILITY

uint get_material_mask() {
#if defined PROGRAM_GBUFFERS_TERRAIN || defined PROGRAM_GBUFFERS_WATER
    // Terrain
    return uint(max0(mc_Entity.x - 10000.0));
#elif defined PROGRAM_GBUFFERS_ENTITIES || \
    defined PROGRAM_GBUFFERS_ENTITIES_TRANSLUCENT
    // Entities
    uint id = uint(max(entityId - 10000, 0));
#ifdef IS_IRIS
    uint item_id = uint(max(currentRenderedItemId - 10000, 0));
    id = id == 100 ? item_id : id;
#ifdef EXTRA_GLOW
    if (item_id == 202u) id = item_id; // [Patch r59] totem in anyone's hand
#endif
#ifdef TRIM_GLOW
    // [Patch trims] armor trim layer on any entity
    id = (120u <= item_id && item_id <= 130u) ? item_id : id;
#endif
#endif
    return id;
#elif defined PROGRAM_GBUFFERS_BLOCK || \
    defined PROGRAM_GBUFFERS_BLOCK_TRANSLUCENT
    // Block entities
    return uint(max(blockEntityId - 10000, 0));
#elif ( \
    defined PROGRAM_GBUFFERS_HAND || defined PROGRAM_GBUFFERS_HAND_WATER \
) && defined IS_IRIS
    return uint(max(currentRenderedItemId - 10000, 0));
#elif defined PROGRAM_GBUFFERS_BEACONBEAM || defined PROGRAM_GBUFFERS_SPIDEREYES
    // Glowing stuff
    light_levels.x = 1.0;
    return 32u; // full emissive
#else
    // Other
    return 0u;
#endif
}

mat3 get_tbn_matrix() {
    // [Patch r42] flat items' 1-pixel edge strips (and some models) give a zero
    // tangent or normal; normalize(0) is NaN and broke normal mapping/parallax
    vec3 n = gl_NormalMatrix * gl_Normal;
    if (!(dot(n, n) > 1e-10)) n = vec3(0.0, 0.0, 1.0);
    n = normalize(n);
    vec3 t = gl_NormalMatrix * at_tangent.xyz;
    t -= n * dot(n, t);
    if (!(dot(t, t) > 1e-10)) t = abs(n.y) < 0.9 ? cross(vec3(0.0, 1.0, 0.0), n) : cross(vec3(1.0, 0.0, 0.0), n);
    t = normalize(t);
    mat3 tbn;
    tbn[0] = mat3(gbufferModelViewInverse) * t;
    tbn[2] = mat3(gbufferModelViewInverse) * n;
    tbn[1] = cross(tbn[0], tbn[2]) * (at_tangent.w < 0.0 ? -1.0 : 1.0);
    return tbn;
}

#endif // INCLUDE_VERTEX_UTILITY

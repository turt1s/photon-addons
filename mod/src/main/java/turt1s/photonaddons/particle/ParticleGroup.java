package turt1s.photonaddons.particle;

import java.util.Set;

/** Headings for Minecraft's own particles in the particle list. Modded ones are listed under their mod's name. */
enum ParticleGroup {
    COMBAT("Combat", Set.of("crit", "enchanted_hit", "damage_indicator", "sweep_attack", "explosion", "flash", "firework",
            "gust", "small_gust", "dust_pillar", "totem_of_undying", "sonic_boom", "poof")),
    MAGIC("Potions & Magic", Set.of("effect", "instant_effect", "entity_effect", "witch", "enchant", "portal", "reverse_portal",
            "dragon_breath", "end_rod", "infested", "trial_omen", "raid_omen", "ominous_spawning", "trial_spawner_detection",
            "trial_spawner_detection_ominous", "vault_connection", "nautilus", "trail")),
    FIRE("Fire & Smoke", Set.of("flame", "small_flame", "soul_fire_flame", "copper_fire_flame", "lava", "smoke", "large_smoke",
            "white_smoke", "campfire_cosy_smoke", "campfire_signal_smoke", "soul", "dripping_lava", "falling_lava", "landing_lava",
            "dripping_dripstone_lava", "falling_dripstone_lava")),
    BLOCKS("Blocks, Items & Dust", Set.of("block", "block_marker", "block_crumble", "falling_dust", "dust", "dust/redstone",
            "dust_color_transition", "item", "item_slime", "item_snowball", "item_cobweb", "composter", "electric_spark", "scrape",
            "wax_on", "wax_off", "dust_plume", "note", "dripping_honey", "falling_honey", "landing_honey",
            "dripping_obsidian_tear", "falling_obsidian_tear", "landing_obsidian_tear")),
    MOBS("Mobs & Sculk", Set.of("angry_villager", "happy_villager", "heart", "sneeze", "spit", "egg_crack", "glow", "squid_ink",
            "glow_squid_ink", "dolphin", "vibration", "sculk_charge", "sculk_charge_pop", "sculk_soul", "shriek")),
    WATER("Water & Weather", Set.of("bubble", "bubble_pop", "bubble_column_up", "current_down", "underwater", "splash", "rain",
            "fishing", "cloud", "snowflake", "dripping_water", "falling_water", "dripping_dripstone_water",
            "falling_dripstone_water")),
    NATURE("Nature", Set.of("ash", "white_ash", "crimson_spore", "warped_spore", "mycelium", "falling_nectar",
            "falling_spore_blossom", "spore_blossom_air", "cherry_leaves", "pale_oak_leaves", "tinted_leaves", "firefly")),
    OTHER("Other", Set.of());

    final String label;
    private final Set<String> keys;

    ParticleGroup(String label, Set<String> keys) {
        this.label = label;
        this.keys = keys;
    }

    static ParticleGroup of(ParticleEntry e) {
        String key = e.key.substring(e.key.indexOf(':') + 1);
        for (ParticleGroup g : values()) if (g.keys.contains(key)) return g;
        return OTHER;
    }
}

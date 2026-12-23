package turt1s.photonaddons.particle;

import com.mojang.blaze3d.platform.NativeImage;
import net.minecraft.resources.Identifier;

import java.util.Set;
import java.util.regex.Pattern;

/**
 * The shader can't tell particles apart, so textures that should glow are marked when
 * they are loaded, by nudging their alpha (at most 5/255, invisible):
 *   alpha % 8 == 6  glows and gives light
 *   alpha % 8 == 4  glows only
 *   alpha % 8 == 2  only when the particle has a real color (textures shared by smoke
 *                   and redstone dust, or by water and lava drips)
 * Works on whatever textures are loaded, so resource packs keep their own particle art.
 * A resource pack that already carries the marks is left as it is.
 */
public final class GlowTags {
    public static final int LIGHT = 6, GLOW = 4, COLORED = 2;

    private static final Pattern GLOW_AND_LIGHT = Pattern.compile("angry|glint|critical_hit|enchanted_hit|glow|sga_.|glitter_\\d+"
            + "|explosion_\\d+|spark_\\d+|flame|flash|copper_fire_flame|soul_fire_flame|soul_\\d+"
            + "|firefly|heart|goldheart_\\d+|lava|note|nautilus|ominous_spawning|raid_omen|trial_omen"
            + "|trial_spawner_detection(_ominous)?_\\d+|vault_connection|sculk_charge(_pop)?_\\d+"
            + "|sculk_soul_\\d+|shriek|sonic_boom_\\d+|vibration|spell_\\d+|effect_\\d+|sweep_\\d+");
    private static final Pattern GLOW_ONLY = Pattern.compile("damage|bubble|bubble_pop_\\d+|drip_(fall|hang|land)");
    private static final Pattern IF_COLORED = Pattern.compile("generic_\\d+");
    /** Mods whose particles are all magic or impact effects. */
    private static final Set<String> GLOWING_MODS = Set.of("maseffects", "particle_effects");

    private GlowTags() {}

    /** The mark for a particle texture, 0 = none. */
    static int ruleFor(Identifier sprite) {
        if (GLOWING_MODS.contains(sprite.getNamespace())) return LIGHT;
        if (!sprite.getNamespace().equals("minecraft")) return 0;
        String name = sprite.getPath();
        if (GLOW_AND_LIGHT.matcher(name).matches()) return LIGHT;
        if (GLOW_ONLY.matcher(name).matches()) return GLOW;
        return IF_COLORED.matcher(name).matches() ? COLORED : 0;
    }

    /** The mark a texture already carries, 0 = none. */
    static int existing(NativeImage img) {
        int mark = 0;
        for (int y = 0; y < img.getHeight(); y++) {
            for (int x = 0; x < img.getWidth(); x++) {
                int a = img.getPixel(x, y) >>> 24;
                if (a == 0) continue;
                int m = a & 7;
                if (m != LIGHT && m != GLOW && m != COLORED || mark != 0 && m != mark) return 0;
                mark = m;
            }
        }
        return mark;
    }

    /** Marks a freshly loaded particle texture. */
    public static void apply(Identifier sprite, NativeImage img) {
        int mark = ruleFor(sprite);
        if (mark == 0 || existing(img) != 0) return;
        for (int y = 0; y < img.getHeight(); y++) {
            for (int x = 0; x < img.getWidth(); x++) {
                int c = img.getPixel(x, y), a = c >>> 24;
                if (a != 0) img.setPixel(x, y, c & 0xFFFFFF | nearest(a, mark) << 24);
            }
        }
    }

    /** Closest alpha in 1..254 with this remainder; the lower one if two are as close. */
    static int nearest(int a, int mark) {
        for (int d = 0; ; d++) {
            if (a - d >= 1 && a - d <= 254 && (a - d & 7) == mark) return a - d;
            if (a + d <= 254 && (a + d & 7) == mark) return a + d;
        }
    }
}

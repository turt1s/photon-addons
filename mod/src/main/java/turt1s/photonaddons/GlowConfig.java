package turt1s.photonaddons;

import net.fabricmc.loader.api.FabricLoader;

import java.io.Reader;
import java.io.Writer;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Properties;

/** XP orb switches. config/photonaddons.properties */
public final class GlowConfig {
    public static boolean xpGlowDelay = true;
    public static boolean xpGlowDesync = true;

    private GlowConfig() {}

    private static Path path(String name) { return FabricLoader.getInstance().getConfigDir().resolve(name); }

    public static void load() {
        Path own = path("photonaddons.properties");
        boolean first = !Files.exists(own);
        // these switches used to be part of PvP Tweaks: take them over once
        Path from = first ? path("pvptweaks.properties") : own;
        Properties p = new Properties();
        if (Files.exists(from)) {
            try (Reader r = Files.newBufferedReader(from)) {
                p.load(r);
            } catch (Exception ignored) {
            }
        }
        xpGlowDelay = Boolean.parseBoolean(p.getProperty("xpGlowDelay", "true").trim());
        xpGlowDesync = Boolean.parseBoolean(p.getProperty("xpGlowDesync", "true").trim());
        if (first) save();
    }

    public static void save() {
        Properties p = new Properties();
        p.setProperty("xpGlowDelay", Boolean.toString(xpGlowDelay));
        p.setProperty("xpGlowDesync", Boolean.toString(xpGlowDesync));
        try (Writer w = Files.newBufferedWriter(path("photonaddons.properties"))) {
            p.store(w, "Photon Addons: XP orbs. Particles are in photonaddons-particles.json");
        } catch (Exception ignored) {
        }
    }
}

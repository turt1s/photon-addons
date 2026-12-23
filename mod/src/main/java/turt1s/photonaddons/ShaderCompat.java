package turt1s.photonaddons;

import net.fabricmc.loader.api.FabricLoader;

public final class ShaderCompat {
    private static final boolean IRIS = FabricLoader.getInstance().isModLoaded("iris");

    private ShaderCompat() {}

    /** True while a shader pack is in use. */
    public static boolean shadersOn() { return IRIS && IrisHook.shadersOn(); }

    /** True while the glow shader (patched Photon r50+), which understands the particle list, is on. */
    public static boolean shaderReady() { return IRIS && IrisHook.shadersOn() && IrisHook.patchBuild() >= 50; }

    /** Kept in its own class so Iris classes are only touched when Iris is installed. */
    private static final class IrisHook {
        private static Object checkedPack = null;
        private static int patchBuild = 0;

        static boolean shadersOn() { return net.irisshaders.iris.api.v0.IrisApi.getInstance().isShaderPackInUse(); }

        /** The pack's version number, 0 for any other shader pack. */
        static int patchBuild() {
            try {
                var pack = net.irisshaders.iris.Iris.getCurrentPack().orElse(null);
                if (pack != checkedPack) {
                    checkedPack = pack;
                    patchBuild = 0;
                    var option = pack == null ? null : pack.getShaderPackOptions().getOptionSet().getStringOptions().get("PATCH_BUILD");
                    // the pack's own value: a settings file copied from an older build may hold an old number
                    if (option != null) patchBuild = Integer.parseInt(option.getOption().getDefaultValue());
                }
            } catch (RuntimeException | LinkageError e) {
                patchBuild = 0; // another Iris version: treat it as a different shader
            }
            return patchBuild;
        }
    }
}

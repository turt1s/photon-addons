package turt1s.photonaddons.mixin;

import com.mojang.blaze3d.vertex.PoseStack;
import com.mojang.blaze3d.vertex.VertexConsumer;
import net.minecraft.client.renderer.entity.ExperienceOrbRenderer;
import net.minecraft.client.renderer.entity.state.ExperienceOrbRenderState;
import net.minecraft.util.Mth;
import net.minecraft.world.entity.ExperienceOrb;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Unique;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.ModifyArgs;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;
import org.spongepowered.asm.mixin.injection.invoke.arg.Args;
import turt1s.photonaddons.ShaderCompat;
import turt1s.photonaddons.GlowConfig;
import turt1s.photonaddons.XpOrbSeed;

/**
 * Tells the patched Photon (r31+) about each XP orb through its vertex colour,
 * only while a shader pack is on (vanilla rendering is untouched):
 *  blue  128..255 = glow amount (none for the first 1.5 s, then fades in)
 *  red   = this orb's place in the colour loop (r32+), green = its loop speed
 *  alpha = 131 instead of 128, so nothing else is mistaken for an orb (r34+)
 * Vanilla blue never goes above ~51, so the shader can tell it apart.
 */
@Mixin(ExperienceOrbRenderer.class)
public class XpOrbGlowMixin {
    @Unique private static boolean photonaddons$active = false;
    @Unique private static float photonaddons$glow = 1.0f;
    @Unique private static int photonaddons$phase = 0;
    @Unique private static int photonaddons$speed = 128;

    @Inject(method = "extractRenderState(Lnet/minecraft/world/entity/ExperienceOrb;Lnet/minecraft/client/renderer/entity/state/ExperienceOrbRenderState;F)V", at = @At("TAIL"))
    private void photonaddons$seed(ExperienceOrb orb, ExperienceOrbRenderState state, float partialTick, CallbackInfo ci) {
        ((XpOrbSeed) state).photonaddons$setSeed(orb.getUUID().hashCode());
    }

    // the geometry lambda in submit(); runs right before the four vertex() calls
    @Inject(method = "method_72982", at = @At("HEAD"), remap = false)
    private static void photonaddons$readAge(int a, int b, float c, float d, ExperienceOrbRenderState state, float e, float f,
                                          PoseStack.Pose pose, VertexConsumer consumer, CallbackInfo ci) {
        photonaddons$active = (GlowConfig.xpGlowDelay || GlowConfig.xpGlowDesync) && ShaderCompat.shadersOn();
        if (!photonaddons$active) return;
        if (GlowConfig.xpGlowDelay) {
            float t = Mth.clamp((state.ageInTicks - 30.0f) / 30.0f, 0.0f, 1.0f);
            photonaddons$glow = t * t * (3.0f - 2.0f * t);
        } else {
            photonaddons$glow = 1.0f;
        }
        if (GlowConfig.xpGlowDesync) {
            int h = ((XpOrbSeed) state).photonaddons$getSeed() * 0x9E3779B1;
            photonaddons$phase = (h >>> 24) & 255;
            photonaddons$speed = (h >>> 16) & 255;
        } else {
            photonaddons$phase = 0;
            photonaddons$speed = 128;
        }
    }

    @ModifyArgs(method = "vertex", at = @At(value = "INVOKE",
            target = "Lcom/mojang/blaze3d/vertex/VertexConsumer;setColor(IIII)Lcom/mojang/blaze3d/vertex/VertexConsumer;"))
    private static void photonaddons$encode(Args args) {
        if (!photonaddons$active) return;
        args.set(0, photonaddons$phase);
        args.set(1, photonaddons$speed);
        args.set(2, 128 + Math.round(photonaddons$glow * 127.0f));
        args.set(3, 131); // exact marker (vanilla alpha is 128), patched Photon r34+
    }
}

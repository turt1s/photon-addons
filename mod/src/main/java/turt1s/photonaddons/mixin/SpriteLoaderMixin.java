package turt1s.photonaddons.mixin;

import net.minecraft.client.renderer.texture.SpriteContents;
import net.minecraft.client.renderer.texture.SpriteLoader;
import net.minecraft.resources.Identifier;
import org.spongepowered.asm.mixin.Final;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;
import turt1s.photonaddons.particle.GlowTags;

import java.util.List;
import java.util.concurrent.Executor;

/** Marks glowing particle textures for the shader before they go to the graphics card. */
@Mixin(SpriteLoader.class)
public class SpriteLoaderMixin {
    @Shadow @Final private Identifier location;

    @Inject(method = "stitch", at = @At("HEAD"))
    private void photonaddons$mark(List<SpriteContents> sprites, int mipLevel, Executor executor,
                                    CallbackInfoReturnable<SpriteLoader.Preparations> cir) {
        if (!location.getPath().equals("textures/atlas/particles.png")) return;
        for (SpriteContents s : sprites) GlowTags.apply(s.name(), ((SpriteContentsAccessor) s).photonaddons$image());
    }
}

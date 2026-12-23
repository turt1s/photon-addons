package turt1s.photonaddons.mixin;

import net.minecraft.client.renderer.entity.state.ExperienceOrbRenderState;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Unique;
import turt1s.photonaddons.XpOrbSeed;

/** Gives each XP orb render state its entity's random seed (for its own glow timing). */
@Mixin(ExperienceOrbRenderState.class)
public class XpOrbStateMixin implements XpOrbSeed {
    @Unique private int photonaddons$seed;

    @Override public int photonaddons$getSeed() { return photonaddons$seed; }
    @Override public void photonaddons$setSeed(int seed) { photonaddons$seed = seed; }
}

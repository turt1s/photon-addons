package turt1s.photonaddons.mixin;

import net.minecraft.client.particle.SingleQuadParticle;
import net.minecraft.util.ARGB;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.Shadow;
import org.spongepowered.asm.mixin.Unique;
import turt1s.photonaddons.particle.ParticleEntry;
import turt1s.photonaddons.particle.ParticleTag;

@Mixin(SingleQuadParticle.class)
public abstract class SingleQuadParticleMixin implements ParticleTag {
    @Shadow protected float rCol;
    @Shadow protected float gCol;
    @Shadow protected float bCol;
    @Unique private ParticleEntry photonaddons$entry;

    @Override public void photonaddons$setEntry(ParticleEntry entry) { photonaddons$entry = entry; }

    @Override public ParticleEntry photonaddons$getEntry() { return photonaddons$entry; }

    @Override public int photonaddons$getColor() { return ARGB.colorFromFloat(1.0f, rCol, gCol, bCol) & 0xFFFFFF; }
}

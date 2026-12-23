package turt1s.photonaddons.particle;

/** Added to every quad particle: which menu entry it belongs to. */
public interface ParticleTag {
    void photonaddons$setEntry(ParticleEntry entry);

    ParticleEntry photonaddons$getEntry();

    /** Current colour as 0xRRGGBB. */
    int photonaddons$getColor();
}

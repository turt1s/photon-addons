package turt1s.photonaddons;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.resource.ResourceManagerHelper;
import net.fabricmc.fabric.api.resource.SimpleSynchronousResourceReloadListener;
import net.minecraft.resources.Identifier;
import net.minecraft.server.packs.PackType;
import net.minecraft.server.packs.resources.ResourceManager;
import turt1s.photonaddons.particle.ParticleDefaults;
import turt1s.photonaddons.particle.ParticleLights;

public class PhotonAddons implements ClientModInitializer {
    @Override
    public void onInitializeClient() {
        GlowConfig.load();
        ParticleLights.load();
        ResourceManagerHelper.get(PackType.CLIENT_RESOURCES).registerReloadListener(new SimpleSynchronousResourceReloadListener() {
            @Override
            public Identifier getFabricId() { return Identifier.fromNamespaceAndPath("photonaddons", "particle_defaults"); }

            @Override
            public void onResourceManagerReload(ResourceManager manager) { ParticleDefaults.invalidate(); }
        });
    }
}

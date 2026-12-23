# Photon Addons

![A Minecraft base at night with glowing ores, armor trims, enchanted items and glow berries lighting up the blocks around them](banner.png)

**The Photon shader, but your gear and your world glow.** Ores, armor trims, enchanted items, particles and XP orbs shine in the dark and light up the blocks around them in their own color.

For Minecraft 1.21.11 (Fabric + Iris). Free. Made by turt1s.

## Why you might want it
- **Glow that lights things up.** A diamond ore, a gold trim or a flame particle casts real colored light, not just a bright texture.
- **You choose what glows.** Almost every glow has its own switch and brightness slider, all on one menu page.
- **Cleaner than the original Photon.** It fixes 11 problems, such as orange hitbox lines, hard-to-read nametags, grainy reflections and held items that flash.
- **Still Photon.** The sky, clouds, fog and colors are the same as in the original.

## Before and after

Original Photon on the left, Photon Addons on the right.

![Three players in trimmed armor at night, dark on the left and glowing on the right](images/compare/armor-trims.jpg)

![A lush cave with glowing ores on the right](images/compare/ores-lush-cave.jpg)

![A cozy wooden room with glowing blocks and items on the right](images/compare/cozy-base.jpg)

**[See more photos and the full list of features and fixes](FEATURES.md)**

## Download

| | What it is | Do I need it? | |
|---|---|---|---|
| <img src="images/photon-addons.png" width="64" alt=""> | **Shader**<br>The edited Photon shader, with all the glow, light and fixes | **Yes** | **[Download](https://github.com/turt1s/photon-addons/raw/main/downloads/PhotonAddons-Shader-r56.zip)** |
| <img src="images/photon-addons.png" width="64" alt=""> | **Photon Addons mod**<br>Makes particles glow, with a setting for every single one. Also adds the XP orb fade and trim switches for each armor piece | Recommended | **[Download](https://github.com/turt1s/photon-addons/raw/main/downloads/photonaddons-1.0.2.jar)** |
| <img src="images/glowing-ores.png" width="64" alt=""> | **Glowing Ores**<br>Resource pack: normal ores, but the ore part glows | Pick one ore pack | **[Download](https://github.com/turt1s/photon-addons/raw/main/downloads/Glowing-Ores.zip)** |
| <img src="images/glowing-highlighted-ores.png" width="64" alt=""> | **Glowing Highlighted Ores**<br>Resource pack: ores with a glowing outline, easier to spot | Pick one ore pack | **[Download](https://github.com/turt1s/photon-addons/raw/main/downloads/Glowing-Highlighted-Ores.zip)** |
| <img src="images/glowing-trim-items.png" width="64" alt=""> | **Glowing Trim Items**<br>Resource pack: trims also glow on armor you hold or drop | Optional | **[Download](https://github.com/turt1s/photon-addons/raw/main/downloads/Glowing-Trim-Items.zip)** |

Don't unzip anything. The files are ready to use.

## Needs
You need the 1.21.11 version of each of these.

| | Shader | Photon Addons mod |
|---|---|---|
| [Fabric](https://fabricmc.net/use/installer/) | Yes | Yes |
| [Iris](https://modrinth.com/mod/iris) and [Sodium](https://modrinth.com/mod/sodium) | Yes | Yes, to use the shader |
| [Fabric API](https://modrinth.com/mod/fabric-api) | No | Yes |
| The shader from this page | | Yes, the mod does nothing without it |

The resource packs only need the shader.

## Supports
All of these are optional. Nothing breaks if you leave them out.

| Mod or pack | What you get |
|---|---|
| [Mod Menu](https://modrinth.com/mod/modmenu) | Opens the Photon Addons settings, where you set each particle |
| [Enchantment Outlines](https://modrinth.com/resourcepack/glowing-glints) by Tixul (resource pack) | Enchanted items get a glowing outline that gives off light |
| [MasEffects](https://modrinth.com/mod/mas-effects) by MasUN0 | Its particles glow and get their own settings tab. MasEffects also needs [Cloth Config](https://modrinth.com/mod/cloth-config), or the game crashes when it starts |
| [Particle Effects](https://modrinth.com/mod/particle-effects) by LopyMine and KlashRaick | Its particles glow, each with its own setting |
| Other mods that add particles | Most of their particles show up in the settings too, so you can make them glow |
| [PvP Tweaks](https://github.com/turt1s/pvp-tweaks) 1.2.0 or newer | Its shield break burst gets its own glow setting |
| [Distant Horizons](https://modrinth.com/mod/distanthorizons) | Works with the shader. This support comes from Photon |

## Install
1. Install [Fabric](https://fabricmc.net/use/installer/) for Minecraft 1.21.11.
2. Put Iris, Sodium, Fabric API, Mod Menu and the **Photon Addons mod** in your `mods` folder.
3. Put the **shader** in your `shaderpacks` folder, and any **resource packs** in your `resourcepacks` folder.
4. Start the game. Turn on the resource packs in Options > Resource Packs, and pick the shader in Options > Video Settings > Shader Packs.
5. **Turn on the light:** in the shader's settings, open **Glow & Lights** and turn on **Colored Lights**. Without it, things glow but don't light up the blocks around them.

Can't find the folders? In the Minecraft Launcher, open Installations and click the folder icon next to your version.

## Good to know
- **No ore pack?** Ores can still glow. Set Glow & Lights > Ores > Glowing Part to Automatic.
- **Glowing enchanted items** need the Enchantment Outlines pack, which we can't include here.
- **Particle settings** are in Mod Menu > Photon Addons.
- **Low FPS?** Turn off Particles Give Light first, then Colored Lights.

Playing PvP? Our other mod, [PvP Tweaks](https://github.com/turt1s/pvp-tweaks), works with or without this shader.

## Older versions
[Every version we made](HISTORY.md), with its date, what changed and why.

## Credits
This is an unofficial edit of [Photon](https://github.com/sixthsurge/photon) v1.3b by SixthSurge, who did not make or approve it. Please don't report its bugs to them.
Glowing Highlighted Ores is based on Highlighted Ores by FIRESTAR09_10. See [CREDITS.md](CREDITS.md) and [LICENSE.md](LICENSE.md) for everything else.

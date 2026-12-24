# Everything Photon Addons does

By turt1s. Made for Minecraft 1.21.11 on Fabric with Iris.

This list compares the edited shader with the original Photon v1.3b by SixthSurge. It covers shader build r59 and Photon Addons 1.0.2.

This is an unofficial edit. SixthSurge did not make or approve it, so please don't report problems with it to them.

## How is this different from the original Photon?

Photon Addons has two main parts: an edited copy of the Photon shader, and a small mod that goes with it.

- **What stays the same:** the sky, clouds, fog and color grading are Photon's own.
- **What the shader fixes:** 7 problems we found in the original, such as orange hitbox lines, faint nametags, dull metal and held items flashing. The full list is below.
- **What the shader adds:** ores, armor trims, enchanted items, particles, XP orbs and many blocks and items can glow and light up the area around them. It also has new reflection settings and one menu for all the glow settings.
- **What the mod does:** it tells the shader which particles should glow and lets you set each one. It also controls XP orb glow and the switch for each armor piece's trim. It does not fix Photon by itself. The fixes are in the shader.

## See the difference

Original Photon is on the left and Photon Addons is on the right. Both sides show the same spot at the same time of day, with Photon's **Colored Lights** setting turned on. The left side has no glow packs, because the original Photon does not use them.

### What we added

**Armor trims light up the night**

![Three players in trimmed netherite armor on a cherry blossom hill at night, dark on the left and glowing on the right](images/compare/armor-trims.jpg)

Diamond, gold and amethyst trims glow in their own color and light up the grass and trees around them.

**Ores glow in caves**

![A lush cave with glow berries, with glowing red, blue and green ores on the right](images/compare/ores-lush-cave.jpg)

Each ore casts light in its own color. This uses our Glowing Ores pack.

![A dark stone cave, almost black on the left and lit by colored ores on the right](images/compare/ores-cave.jpg)

The same thing in a plain stone cave with no other light.

**A cozy base with its own colors**

![A wooden room with bookshelves, respawn anchors, ender chests and dropped items](images/compare/cozy-base.jpg)

Respawn anchors shine purple instead of orange. Ender chests, firefly bushes and dropped items like blaze rods and magma cream glow too.

**XP orbs**

![XP orbs on a flower hill at night, faint on the left and glowing on the right](images/compare/xp-orbs.jpg)

They glow, fade slowly between green and yellow, and light up the ground. This needs the Photon Addons mod.

**Totem pops**

![A player popping a totem at night with glowing particles on the right](images/compare/totem-pop-particles.jpg)

The particles light up the player and the ground. The gold trim glows as well. This needs the Photon Addons mod.

**Totems of undying**

![A totem in the offhand, one on the ground and one in another player's hand at night, dark on the left, glowing gold on the right](images/compare/totems.jpg)

Totems glow and give off warm gold light in your hand, on the ground and in other players' hands. No resource pack is needed.

**End crystals**

![Two end crystals at night and one in the hand](images/compare/end-crystals.jpg)

In the original, only the core of a placed crystal glows. Here the outer shell and the crystal in your hand glow too, and placed crystals light up the area in pink. The crystal in your hand also gives light if you turn on Handheld Lighting, which is off by default.

**Enchanted gear**

![Two players in enchanted armor at night with a glowing purple shimmer on the right](images/compare/enchanted-gear.jpg)

Minecraft's own enchantment shimmer glows in the dark. This does not need a resource pack.

**Calm reflections**

![The same room with grainy reflections on the left and smooth ones on the right](images/compare/steady-reflections.jpg)

Reflections on slightly rough surfaces are grainy in the original. That is how Photon draws them, not a mistake. This uses Specular Mapping and a small test pack that gives the floor a rough metal surface.

### What we fixed

**Metal keeps its shine**

![A room with an iron floor, dull on the left and reflecting lamps and windows on the right](images/compare/metal-shine.jpg)

With Specular Mapping on, iron loses its reflections in the original if your resource pack has no data for it.

**Readable nametags**

![Two players with nametags against the sky, with the dark box missing on the left](images/compare/nametags.jpg)

The dark box behind a name no longer disappears against the sky.

**True hitbox colors**

![Hitboxes on a player and a pig, orange and purple lines on the left, red and blue on the right](images/compare/hitbox-lines.jpg)

The red line looked orange and the blue line looked purple.

**Held blocks hide what's behind them**

![A quartz block in the hand with purple armor showing through it on the left](images/compare/held-block.jpg)

The enchantment shimmer on armor behind the block shows through it in the original.

**Held items don't flash**

![A glow item frame in the hand at night, washed out with a pale border around it on the left, normal on the right](images/compare/held-item-flash.jpg)

- **Problem:** with Edge Highlight on (it's off by default), the item in your hand lights up with a pale border around it when you face north, east, south or west.
- **Why it happens:** Edge Highlight brightens the edges of anything lined up with the block grid. In those four directions, the item in your hand lines up too, so it gets brightened like a block.
- **Fix:** Edge Highlight now skips items and only brightens the world.

<sub>The left picture is from a video of our own shader before the fix. The original Photon has the same problem, but this item looks darker there, because the glow of the item frame itself is ours. The right picture is the newest build in a different spot, facing the same way.</sub>

## Everything at a glance

| Piece | What it does | Compared with | What is different |
| --- | --- | --- | --- |
| Edited Photon shader | Makes the world look like Photon, with glowing things that light up the area | Photon v1.3b by SixthSurge | 7 problems fixed, plus new glow, light and reflection settings |
| Photon Addons mod | Controls glow and light for particles, XP orbs and armor trims | Nothing, it is new | Only works together with the edited shader |
| Glowing Ores | Makes ores glow in the edited shader | Vanilla ores | Same look, but the ore part glows |
| Glowing Highlighted Ores | Makes outlined ores glow in the edited shader | Highlighted Ores by FIRESTAR09_10 | The ore and its outline glow, except coal |
| Glowing Trim Items | Makes trims glow on held and dropped armor | Vanilla armor items | Same look, but the trim glows |

## Problems in the original Photon that we fixed

We ran the unedited original (v1.3-maintenance, commit 90451cc) and build r58 side by side in Minecraft 1.21.11 with Iris 1.10.7. Each of these shows up in the original and is gone in ours.

Our shader is based on Photon v1.3b. The newer Photon v1.4 is also out. We tested it too, and all 7 of these problems are still there. Our shader does not include what v1.4 added.

| What went wrong | Now |
| --- | --- |
| Red hitbox and debug lines looked orange, because they went through Photon's lighting and final color processing | Lines are drawn in their exact color, on top of the finished picture |
| The dark box behind nametags disappeared against the sky | The box stays visible everywhere, and you can make it darker |
| With Edge Highlight on, the item in your hand got brighter edges whenever you faced north, east, south or west | Edge Highlight only affects the world, not items |
| The enchantment shimmer on things behind a held block could be seen through the block | The held block hides what is behind it |
| With Specular Mapping on, iron blocks, anvils and other metals lost their shine if the resource pack had no data for them | They keep Photon's own metal look |
| Rain puddles could form on top of the block in your hand | No puddles on held items |
| With Specular Mapping on, glowing parts of metal surfaces were dimmed (only with resource packs that have glowing metal) | They glow at full strength |

Good to know:

- **Nametags:** Photon draws see-through parts of mobs and items in a simpler way on Minecraft versions before 26.1. Newer versions may behave differently.
- **Just in case:** the shader also has extra checks for broken numbers on flat item models with Normal Mapping on. We could not make that problem happen in game, so it is not in the list.

## New in the shader

These are things we added or changed. Where the original already does part of it, we say so.

### Glow and light

Most of these have separate switches for glowing and for lighting up the area, plus brightness sliders. Lighting up the area usually needs Photon's **Colored Lights** setting, which is off by default.

- **Armor trims:** only the trim pattern glows, in its own color. It works on worn, held and dropped armor. Each armor piece can be set to off, glow, or glow and light.
- **Enchanted items:** the outlines from the Enchantment Outlines pack glow. They light up the area while you hold the item, and dimly when it is on the ground.
- **Enchantment shimmer:** Minecraft's moving purple shimmer can glow in the dark.
- **Ores:** only the ore part of the block glows, not the stone. Coal never glows. It works with our ore packs, or without a pack on the Automatic setting.
- **Particles:** they fade out almost completely. In the original, and in Minecraft itself, they vanish at 10% opacity. Crits, flames, potion swirls, totem particles and many more glow and give off light. This needs the Photon Addons mod.
- **XP orbs:** they glow and fade slowly between green and yellow, instead of flashing fast.
- **Dropped light items:** torches, glowstone and similar items give a dim light on the ground.
- **Blocks:** respawn anchors shine purple instead of orange (brighter with each charge). Ender chests, dragon eggs, firefly bushes and resin glow.
- **Redstone wire:** in the original, all wire lights up the area in red, even without power. Here only powered wire glows, by signal strength, and it does not light up the area.
- **Items:** blaze rods, glowstone dust, glow ink, magma cream, ender pearls, fire charges, XP bottles, dragon's breath and more.
- **Totems of undying:** they glow and give off warm gold light in your hand, on the ground and in other players' hands.
- **End crystals and fireballs:** they already glow in the original. We made them light up the area, and the shell and item of the end crystal glow too.
- **Light From Yourself:** stops your held item, your armor, or both from lighting up the area around you. Other players are not affected.

### Reflections

- **Steady Reflections** (on by default), with a quality slider. Rough surfaces are grainy and shimmer in the original when Specular Mapping is on. That is how Photon draws them, not a mistake. Ours are calm and sharper. Turn it off to get the original look back.
- **Held items:** they are kept out of reflections. Shiny blocks in your hand, like quartz, also stop mirroring what is around you.
- **Glare On Shiny Only** (on by default): the sun and moon only make a bright glare on water, wet surfaces, metal and smooth materials.
- **Water Quality:** a separate slider for water, starting at Photon's own value.
- **Off-Screen Reflections** (off by default): an experiment that reflects blocks you can't see on screen. It looks blocky and costs FPS.

### Menus

- All glow and light settings are on one new screen, **Glow & Lights**.
- Reflection settings are split into normal and advanced.
- Our settings have plain descriptions, and the main screen shows which build you are using.

Photon's sky, clouds, fog and color grading are the same as in the original.

<sub>We also changed the color of thrown wind charges. That is personal preference, not a fix.</sub>

## Photon Addons 1.0.2

A small client mod that goes with the edited shader. It does nothing without it.

- Marks which particles should glow, so you don't need an extra resource pack. Your own particle textures keep their look.
- Adds a list of every particle, including ones from other mods. You can set the light of each from 0 to 400% and turn its glow on or off.
- Gives each XP orb its own color timing, and makes its glow fade in after it appears.
- Makes the switches for each armor piece's trim work.
- Has settings for MasEffects particles if you have that mod.

## Resource packs

| Pack | Built on | What we changed |
| --- | --- | --- |
| Glowing Ores | New | Marks the ore pixels so they glow in our shader. |
| Glowing Highlighted Ores | Highlighted Ores by FIRESTAR09_10 | The ores and their outlines both glow. Coal does not. |
| Glowing Trim Items | New | Makes trims glow on held and dropped armor. |

The enchanted item glow is made for the Enchantment Outlines pack by Tixul. That pack is not included here, because its license does not allow it.

## Performance

We have not measured how much FPS the glow and light features cost. If your FPS drops, turn off Particles Give Light first. The newest builds skip some unneeded work, but our own FPS tests showed no clear gain from that.

## Credits and license

- **Photon Shaders** by SixthSurge. Their license lets people share changed versions for free. It does not allow uploads to sites that pay creators, such as Modrinth and CurseForge, without written permission.
- **Highlighted Ores** by FIRESTAR09_10, MIT license.
- **Enchantment Outlines** by Tixul (not included).
- **MasEffects** by MasUN0 (not included).

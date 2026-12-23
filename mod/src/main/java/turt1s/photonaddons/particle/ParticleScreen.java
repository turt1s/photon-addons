package turt1s.photonaddons.particle;

import net.fabricmc.loader.api.FabricLoader;
import net.minecraft.ChatFormatting;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiGraphics;
import net.minecraft.client.gui.components.AbstractSliderButton;
import net.minecraft.client.gui.components.Button;
import net.minecraft.client.gui.components.ContainerObjectSelectionList;
import net.minecraft.client.gui.components.EditBox;
import net.minecraft.client.gui.components.Tooltip;
import net.minecraft.client.gui.components.events.GuiEventListener;
import net.minecraft.client.gui.narration.NarratableEntry;
import net.minecraft.client.gui.screens.ConfirmLinkScreen;
import net.minecraft.client.gui.screens.ConfirmScreen;
import net.minecraft.client.gui.screens.Screen;
import net.minecraft.client.renderer.RenderPipelines;
import net.minecraft.client.renderer.texture.TextureAtlasSprite;
import net.minecraft.data.AtlasIds;
import net.minecraft.network.chat.CommonComponents;
import net.minecraft.network.chat.Component;
import net.minecraft.resources.Identifier;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.Items;
import turt1s.photonaddons.GlowConfig;
import turt1s.photonaddons.ShaderCompat;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.function.BooleanSupplier;
import java.util.function.Consumer;

/**
 * The whole settings screen. Sections: Minecraft (with the XP orb switches), MasEffects,
 * other mods that add particles, and credits. Searching looks through all of them.
 */
public class ParticleScreen extends Screen {
    private enum Filter {
        ALL("All"), GLOWING("Glowing"), LIT("Giving Light"), CHANGED("Changed By You");

        final String label;
        Filter(String label) { this.label = label; }
    }

    private enum Section {
        MINECRAFT("Minecraft"), MASEFFECTS("MasEffects"), OTHER("Other Mods"), CREDITS("Credits");

        final String label;
        Section(String label) { this.label = label; }

        static Section of(ParticleEntry e) {
            return switch (e.id.getNamespace()) {
                case "minecraft" -> MINECRAFT;
                case "maseffects" -> MASEFFECTS;
                default -> OTHER;
            };
        }
    }

    private static final String MASEFFECTS_PAGE = "https://modrinth.com/mod/mas-effects";
    private static final boolean HAS_MASEFFECTS = FabricLoader.getInstance().isModLoaded("maseffects");

    private static final int LIST_TOP = 80, FOOTER = 32, GAP = 4;

    private final Screen parent;
    private final List<ParticleEntry> entries;
    private final Map<ParticleEntry, String> searchText = new LinkedHashMap<>();
    private final Map<Section, Button> tabs = new EnumMap<>(Section.class);
    private Section section = Section.MINECRAFT;
    private Filter filter = Filter.ALL;
    private String query = "";
    private ParticleList list;
    private EditBox search;
    private Button resetAll;

    public ParticleScreen(Screen parent) {
        super(Component.literal("Photon Addons"));
        this.parent = parent;
        this.entries = new ArrayList<>(ParticleLights.all());
        // by section, then Minecraft's groups or the mod, then name
        entries.sort(Comparator.comparing((ParticleEntry e) -> Section.of(e))
                .thenComparing(e -> ParticleNames.isVanilla(e) ? ParticleGroup.of(e).ordinal() : 0)
                .thenComparing(ParticleNames::heading, String.CASE_INSENSITIVE_ORDER)
                .thenComparing(ParticleNames::name, String.CASE_INSENSITIVE_ORDER));
        for (ParticleEntry e : entries) {
            String note = ParticleNames.note(e);
            searchText.put(e, (ParticleNames.name(e) + " " + e.key + " " + e.key.replace('_', ' ') + " "
                    + ParticleNames.modName(e) + " " + ParticleNames.heading(e) + " " + (note == null ? "" : note)).toLowerCase(Locale.ROOT));
        }
    }

    private int rowWidth() { return Math.min(440, width - 24); }

    @Override
    protected void init() {
        int left = (width - rowWidth()) / 2;
        List<Section> shown = new ArrayList<>(List.of(Section.values()));
        if (entries.stream().noneMatch(e -> Section.of(e) == Section.OTHER)) shown.remove(Section.OTHER);
        int tabWidth = (rowWidth() - GAP * (shown.size() - 1)) / shown.size();
        tabs.clear();
        for (int i = 0; i < shown.size(); i++) {
            Section s = shown.get(i);
            tabs.put(s, addRenderableWidget(Button.builder(Component.literal(s.label), b -> open(s))
                    .bounds(left + i * (tabWidth + GAP), 28, tabWidth, 20).build()));
        }
        int filterWidth = 130;
        search = new EditBox(font, left, 52, rowWidth() - filterWidth - GAP, 20, Component.literal("Search particles"));
        search.setHint(Component.literal("Search by name, group or mod...").withStyle(ChatFormatting.DARK_GRAY));
        search.setMaxLength(64);
        search.setValue(query);
        search.setResponder(s -> {
            query = s;
            list.refill();
            list.setScrollAmount(0);
        });
        addRenderableWidget(search);
        addRenderableWidget(Button.builder(filterLabel(), b -> {
            filter = Filter.values()[(filter.ordinal() + 1) % Filter.values().length];
            b.setMessage(filterLabel());
            list.refill();
            list.setScrollAmount(0);
        }).bounds(left + rowWidth() - filterWidth, 52, filterWidth, 20)
                .tooltip(Tooltip.create(Component.literal("Click to show only some particles"))).build());

        double scroll = list == null ? 0 : list.scrollAmount();
        list = new ParticleList(minecraft, width, height - LIST_TOP - FOOTER, LIST_TOP);
        list.refill();
        list.setScrollAmount(scroll);
        addRenderableWidget(list);

        int y = height - 26;
        resetAll = addRenderableWidget(Button.builder(Component.literal("Reset All Particles"), b -> minecraft.setScreen(new ConfirmScreen(yes -> {
            if (yes) {
                ParticleLights.resetAll();
                ParticleLights.save();
            }
            minecraft.setScreen(this);
        }, Component.literal("Reset all particles?"), Component.literal("Every particle goes back to its default light and glow."))))
                .bounds(width / 2 - 154, y, 150, 20).build());
        addRenderableWidget(Button.builder(CommonComponents.GUI_DONE, b -> onClose()).bounds(width / 2 + 4, y, 150, 20).build());
    }

    private void open(Section s) {
        section = s;
        search.setValue(""); // a search covers every section
        list.refill();
        list.setScrollAmount(0);
    }

    private boolean searching() { return !query.isBlank(); }

    private Component filterLabel() { return Component.literal("Show: " + filter.label); }

    private boolean matches(ParticleEntry e) {
        if (!searching() && Section.of(e) != section) return false;
        boolean shown = switch (filter) {
            case ALL -> true;
            case GLOWING -> e.glow();
            case LIT -> e.light() > 0;
            case CHANGED -> e.isChanged();
        };
        return shown && matchesQuery(searchText.get(e));
    }

    private boolean matchesQuery(String text) {
        for (String word : query.toLowerCase(Locale.ROOT).trim().split("\\s+")) if (!text.contains(word)) return false;
        return true;
    }

    @Override
    public void render(GuiGraphics g, int mouseX, int mouseY, float delta) {
        resetAll.active = entries.stream().anyMatch(ParticleEntry::isChanged);
        tabs.forEach((s, b) -> b.active = searching() || s != section);
        super.render(g, mouseX, mouseY, delta);
        boolean ok = ShaderCompat.shaderReady();
        Component title = ok ? this.title
                : Component.literal("Turn on the patched Photon shader (r50 or newer) to see changes").withStyle(ChatFormatting.YELLOW);
        g.drawCenteredString(font, title, width / 2, 12, 0xFFFFFFFF);
        if (list.children().isEmpty()) {
            g.drawCenteredString(font, Component.literal("No particles match"), width / 2, LIST_TOP + 20, 0xFFA0A0A0);
        }
    }

    @Override
    public void removed() {
        ParticleLights.save();
        GlowConfig.save();
    }

    @Override
    public void onClose() { minecraft.setScreen(parent); }

    // ---------- list ----------

    private final class ParticleList extends ContainerObjectSelectionList<Row> {
        ParticleList(Minecraft mc, int width, int height, int y) {
            super(mc, width, height, y, 26);
            this.centerListVertically = false;
        }

        void refill() {
            List<Row> rows = new ArrayList<>();
            if (section == Section.CREDITS && !searching()) {
                addCredits(rows);
                replaceEntries(rows);
                return;
            }
            if (!HAS_MASEFFECTS && (searching() ? matchesQuery("maseffects") : section == Section.MASEFFECTS)) {
                rows.add(new HeaderRow("MasEffects"));
                rows.add(new LinkRow("Also supports MasEffects!", "Install it, and its particles show up here.", MASEFFECTS_PAGE));
            }
            if ((searching() || section == Section.MINECRAFT) && filter == Filter.ALL && matchesQuery("xp orbs experience fade in colors")) {
                rows.add(new HeaderRow("XP Orbs"));
                rows.add(new SwitchRow("Fade In", "New XP orbs start plain, then their glow and light fade in after 1.5 seconds",
                        () -> GlowConfig.xpGlowDelay, v -> GlowConfig.xpGlowDelay = v));
                rows.add(new SwitchRow("Change Color Separately", "Every XP orb goes from green to yellow at its own pace, instead of all together",
                        () -> GlowConfig.xpGlowDesync, v -> GlowConfig.xpGlowDesync = v));
            }
            String heading = null;
            for (ParticleEntry e : entries) {
                if (!matches(e)) continue;
                String h = ParticleNames.heading(e);
                if (!h.equals(heading)) {
                    rows.add(new HeaderRow(h));
                    heading = h;
                }
                rows.add(new ParticleRow(e));
            }
            replaceEntries(rows);
        }

        private void addCredits(List<Row> rows) {
            rows.add(new HeaderRow("Credits"));
            rows.add(new LinkRow("Photon Addons", "By turt1s. Not made by the authors of Photon.", null));
            rows.add(new LinkRow("Photon Shaders", "By SixthSurge. The shader this mod is for.", "https://github.com/sixthsurge/photon"));
            rows.add(new HeaderRow("Supported Mods (Not Included)"));
            rows.add(new LinkRow("MasEffects", "By MasUN0. MIT license.", MASEFFECTS_PAGE));
            rows.add(new LinkRow("Particle Effects", "By LopyMine and KlashRaick. CC BY-ND 4.0.", "https://modrinth.com/mod/particle_effects"));
            rows.add(new LinkRow("Iris", "By coderbot, IMS212 and others. LGPL-3.0. Runs the shader.", "https://github.com/IrisShaders/Iris"));
        }

        @Override public int getRowWidth() { return ParticleScreen.this.rowWidth(); }
    }

    private abstract static class Row extends ContainerObjectSelectionList.Entry<Row> {}

    private final class HeaderRow extends Row {
        private final Component text;

        HeaderRow(String heading) { text = Component.literal(heading).withStyle(ChatFormatting.BOLD); }

        @Override
        public void renderContent(GuiGraphics g, int mouseX, int mouseY, boolean hovered, float delta) {
            g.drawString(font, text, getContentX(), getContentBottom() - 11, 0xFFFFD75F);
        }

        @Override public List<? extends GuiEventListener> children() { return List.of(); }
        @Override public List<? extends NarratableEntry> narratables() { return List.of(); }
    }

    private static final class SwitchRow extends Row {
        private final String name, tooltip;
        private final BooleanSupplier value;
        private final Button button;

        SwitchRow(String name, String tooltip, BooleanSupplier value, Consumer<Boolean> set) {
            this.name = name;
            this.tooltip = tooltip;
            this.value = value;
            this.button = Button.builder(Component.empty(), b -> {
                set.accept(!value.getAsBoolean());
                refresh();
            }).size(62, 20).tooltip(Tooltip.create(Component.literal(tooltip))).build();
            refresh();
        }

        private void refresh() { button.setMessage(onOff(value.getAsBoolean())); }

        @Override
        public void renderContent(GuiGraphics g, int mouseX, int mouseY, boolean hovered, float delta) {
            if (hovered) g.fill(getX(), getY(), getX() + getWidth(), getY() + getHeight(), 0x20FFFFFF);
            g.drawString(Minecraft.getInstance().font, name, getContentX() + 22, getContentY() + 7, 0xFFFFFFFF);
            button.setPosition(getContentRight() - button.getWidth(), getContentY() + 1);
            button.render(g, mouseX, mouseY, delta);
            if (hovered && mouseX < button.getX()) {
                g.setTooltipForNextFrame(Minecraft.getInstance().font, Minecraft.getInstance().font.split(Component.literal(tooltip), 200), mouseX, mouseY);
            }
        }

        @Override public List<? extends GuiEventListener> children() { return List.of(button); }
        @Override public List<? extends NarratableEntry> narratables() { return List.of(button); }
    }

    /** Two lines of text and a button that opens a web page (Minecraft asks first). */
    private final class LinkRow extends Row {
        private final String title, text;
        private final Button button;

        LinkRow(String title, String text, String url) {
            this.title = title;
            this.text = text;
            this.button = url == null ? null : Button.builder(Component.literal("Open Page"),
                            ConfirmLinkScreen.confirmLink(ParticleScreen.this, url)).size(70, 20)
                    .tooltip(Tooltip.create(Component.literal(url))).build();
        }

        @Override
        public void renderContent(GuiGraphics g, int mouseX, int mouseY, boolean hovered, float delta) {
            g.drawString(font, title, getContentX(), getContentY() + 1, 0xFFFFFFFF);
            g.drawString(font, text, getContentX(), getContentY() + 12, 0xFFA0A0A0);
            if (button == null) return;
            button.setPosition(getContentRight() - button.getWidth(), getContentY() + 1);
            button.render(g, mouseX, mouseY, delta);
        }

        private List<Button> buttons() { return button == null ? List.of() : List.of(button); }
        @Override public List<? extends GuiEventListener> children() { return buttons(); }
        @Override public List<? extends NarratableEntry> narratables() { return buttons(); }
    }

    private static Component onOff(boolean on) {
        return Component.literal(on ? "On" : "Off").withStyle(on ? ChatFormatting.GREEN : ChatFormatting.RED);
    }

    private final class ParticleRow extends Row {
        private final ParticleEntry entry;
        private final String name;
        private final TextureAtlasSprite sprite;
        private final ItemStack item;
        private final Button glow, reset;
        private final LightSlider light;

        ParticleRow(ParticleEntry entry) {
            this.entry = entry;
            this.name = ParticleNames.name(entry);
            List<Identifier> sprites = ParticleDefaults.sprites(entry.id);
            this.sprite = sprites.isEmpty() ? null
                    : minecraft.getAtlasManager().getAtlasOrThrow(AtlasIds.PARTICLES).getSprite(sprites.get(sprites.size() / 2));
            this.item = sprites.isEmpty() ? iconItem(entry.key) : ItemStack.EMPTY;
            this.glow = Button.builder(Component.empty(), b -> {
                entry.setGlow(!entry.glow());
                refresh();
            }).size(62, 20).tooltip(Tooltip.create(Component.literal("Glow: the particle itself shines in the dark"))).build();
            this.light = new LightSlider(entry, this::refresh);
            light.setTooltip(Tooltip.create(Component.literal("Light: how much it lights up the blocks around it")));
            this.reset = Button.builder(Component.literal("Reset"), b -> {
                entry.reset();
                refresh();
            }).size(40, 20).build();
            refresh();
        }

        private void refresh() {
            boolean on = entry.glow();
            glow.setMessage(Component.literal("Glow: ").append(onOff(on)));
            light.sync();
            reset.active = entry.isChanged();
            ParticleDefaults.Look d = entry.defaults();
            reset.setTooltip(Tooltip.create(Component.literal("Default: glow " + (d.glow() ? "on" : "off")
                    + ", light " + (d.light() == 0 ? "off" : d.light() + "%"))));
        }

        @Override
        public void renderContent(GuiGraphics g, int mouseX, int mouseY, boolean hovered, float delta) {
            int x = getContentX(), y = getContentY(), right = getContentRight();
            if (hovered) g.fill(getX(), getY(), getX() + getWidth(), getY() + getHeight(), 0x20FFFFFF);
            if (sprite != null) g.blitSprite(RenderPipelines.GUI_TEXTURED, sprite, x + 1, y + 3, 16, 16);
            else if (!item.isEmpty()) g.renderItem(item, x + 1, y + 3);

            reset.setPosition(right - reset.getWidth(), y + 1);
            light.setWidth(Math.max(80, Math.min(120, getContentWidth() / 3 - 20)));
            light.setPosition(reset.getX() - GAP - light.getWidth(), y + 1);
            glow.setPosition(light.getX() - GAP - glow.getWidth(), y + 1);

            int textX = x + 22, textRight = glow.getX() - GAP;
            boolean cut = font.width(name) > textRight - textX;
            String shown = cut ? font.plainSubstrByWidth(name, textRight - textX - font.width("...")) + "..." : name;
            g.drawString(font, shown, textX, y + 7, entry.isChanged() ? 0xFFFFFF55 : 0xFFFFFFFF);
            if (hovered && mouseX < textRight) {
                List<Component> tip = new ArrayList<>();
                tip.add(Component.literal(name));
                String note = ParticleNames.note(entry);
                if (note != null) tip.add(Component.literal(note).withStyle(ChatFormatting.GRAY));
                tip.add(Component.literal(entry.id.toString()).withStyle(ChatFormatting.DARK_GRAY));
                g.setComponentTooltipForNextFrame(font, tip, mouseX, mouseY);
            }

            glow.render(g, mouseX, mouseY, delta);
            light.render(g, mouseX, mouseY, delta);
            reset.render(g, mouseX, mouseY, delta);
        }

        @Override public List<? extends GuiEventListener> children() { return List.of(glow, light, reset); }
        @Override public List<? extends NarratableEntry> narratables() { return List.of(glow, light, reset); }
    }

    /** Block and item particles have no texture of their own. */
    private static ItemStack iconItem(String key) {
        return new ItemStack(switch (key) {
            case "minecraft:block_marker" -> Items.BARRIER;
            case "minecraft:item" -> Items.IRON_SWORD;
            case "minecraft:item_slime" -> Items.SLIME_BALL;
            case "minecraft:item_snowball" -> Items.SNOWBALL;
            case "minecraft:item_cobweb" -> Items.COBWEB;
            case "minecraft:dust_pillar" -> Items.MACE;
            default -> Items.GRASS_BLOCK;
        });
    }

    private static final class LightSlider extends AbstractSliderButton {
        private final ParticleEntry entry;
        private final Runnable changed;

        LightSlider(ParticleEntry entry, Runnable changed) {
            super(0, 0, 120, 20, Component.empty(), 0.0);
            this.entry = entry;
            this.changed = changed;
        }

        void sync() {
            value = entry.light() / (double) ParticleEntry.MAX_LIGHT;
            updateMessage();
        }

        @Override
        protected void updateMessage() {
            int v = entry.light();
            setMessage(Component.literal("Light: " + (v == 0 ? "Off" : v + "%")));
        }

        @Override
        protected void applyValue() {
            entry.setLight((int) Math.round(value * ParticleEntry.MAX_LIGHT));
            changed.run();
        }
    }
}

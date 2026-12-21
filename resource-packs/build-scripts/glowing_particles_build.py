"""Build the "Glowing Particles" resource pack for patched Photon r25+.

The shader can't tell particles apart, so this pack tags the particle textures
that should glow by nudging their alpha (invisible, at most 4/255):
  alpha % 8 == 6  -> always glows (opaque pixels become 254)
  alpha % 8 == 4  -> glows but never casts light (r33+: damage hearts, water pack)
  alpha % 8 == 2  -> glows only when the particle is tinted a real colour
                     (shared textures: generic_* is both smoke and redstone dust,
                      drip_* is both water and lava). Opaque pixels become 250.
Untagged particles (smoke, clouds, bubbles, splashes, leaves, wind, block and
item break bits) keep alpha 255 and are left alone.

Usage: python3 glowing_particles_build.py <client_assets_minecraft> <maseffects_assets> \
           <particle_effects_assets> <glitter_source_dir> <out.zip>
"""
import io, json, os, re, sys, zipfile
from PIL import Image

mc_dir, mas_dir, pe_dir, glitter_dir, out_zip = sys.argv[1:6]
WATER = "--water" in sys.argv[6:]
# water test version: bubbles, splashes/rain and every drip (incl. water) always glow
WATER_RE = re.compile(r"^(bubble|bubble_pop_\d+|drip_(fall|hang|land))$")  # [r38] rain/water splashes stay plain

ALWAYS = re.compile(r"^(angry|glint|critical_hit|enchanted_hit|glow|sga_.|glitter_\d+|"
                    r"explosion_\d+|spark_\d+|flame|flash|copper_fire_flame|soul_fire_flame|soul_\d+|"
                    r"firefly|heart|goldheart_\d+|lava|note|nautilus|ominous_spawning|raid_omen|trial_omen|"
                    r"trial_spawner_detection(_ominous)?_\d+|vault_connection|sculk_charge(_pop)?_\d+|"
                    r"sculk_soul_\d+|shriek|sonic_boom_\d+|vibration|spell_\d+|effect_\d+|sweep_\d+)$")
# [r33] glow, but never cast light (damage hearts)
NOLIGHT = re.compile(r"^(damage)$")
COLOURED = re.compile(r"^(generic_\d+|drip_(fall|hang|land))$")


def tag(img, residue):
    img = img.convert("RGBA")
    px = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            # nearest alpha in 1..254 with the right residue mod 8
            best = min((v for v in range(1, 255) if v % 8 == residue), key=lambda v: abs(v - a))
            px[x, y] = (r, g, b, best)
    buf = io.BytesIO()
    img.save(buf, "PNG")
    return buf.getvalue()


out = {}
counts = {"always": 0, "coloured": 0, "skipped": 0}

part_dir = os.path.join(mc_dir, "textures", "particle")
for f in sorted(os.listdir(part_dir)):
    if not f.endswith(".png"):
        continue
    name = f[:-4]
    if WATER and WATER_RE.match(name):
        res = 4  # [r33] water particles glow but cast no light (ocean floor flicker)
        counts["always"] += 1
    elif NOLIGHT.match(name):
        res = 4
        counts["always"] += 1
    elif ALWAYS.match(name):
        res = 6
        counts["always"] += 1
    elif COLOURED.match(name):
        res = 2
        counts["coloured"] += 1
    else:
        counts["skipped"] += 1
        continue
    src = os.path.join(part_dir, f)
    # Keep the user's Small Shield & Totem glitter art
    if name.startswith("glitter_") and os.path.exists(os.path.join(glitter_dir, f)):
        src = os.path.join(glitter_dir, f)
    out["assets/minecraft/textures/particle/" + f] = tag(Image.open(src), res)
    meta = src + ".mcmeta"
    if os.path.exists(meta):
        out["assets/minecraft/textures/particle/" + f + ".mcmeta"] = open(meta, "rb").read()

# MasEffects: every effect glows
for root, ns in ((mas_dir, "maseffects"), (pe_dir, "particle_effects")):
    tex_root = os.path.join(root, "textures", "particle")
    for dp, _, fs in os.walk(tex_root):
        for f in sorted(fs):
            p = os.path.join(dp, f)
            rel = os.path.relpath(p, tex_root).replace(os.sep, "/")
            if f.endswith(".png"):
                out["assets/%s/textures/particle/%s" % (ns, rel)] = tag(Image.open(p), 6)
                counts["always"] += 1
            elif f.endswith(".mcmeta"):
                out["assets/%s/textures/particle/%s" % (ns, rel)] = open(p, "rb").read()

out["pack.mcmeta"] = json.dumps({"pack": {
    "description": ("\u00a7bGlowing Particles (Water)\n" if WATER else "\u00a7bGlowing Particles\n") + "\u00a77For patched Photon r33+ (tags which particles glow)",
    "pack_format": 15, "supported_formats": [15, 128], "min_format": 15, "max_format": 128}}, indent=2).encode()

with zipfile.ZipFile(out_zip, "w", zipfile.ZIP_DEFLATED) as z:
    for k in sorted(out):
        z.writestr(k, out[k])
print(counts, len(out), "files ->", out_zip)

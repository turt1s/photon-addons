import json, math, os, shutil, sys
import numpy as np
EO, SST, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
M = 'assets/minecraft/'
def load(p): return json.load(open(p))
def dump(p, d):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    json.dump(d, open(p, 'w'), indent=2)

if os.path.exists(OUT): shutil.rmtree(OUT)
shutil.copytree(EO, OUT, ignore=shutil.ignore_patterns('.DS_Store', '__MACOSX'))

# ---- vanilla on_shelf (SST has none) ----
ON_SHELF = {"rotation": [0,0,0], "translation": [11,18.5,8.7], "scale": [1.4,1.4,1.4]}

# ---- Small Shield transforms, without the removed builtin/entity parent ----
small = {}
for name in ['shield', 'shield_blocking']:
    d = load(f'{SST}/{M}models/item/{name}.json')
    disp = d['display']
    if name == 'shield': disp.setdefault('on_shelf', ON_SHELF)
    # Hotbar: use vanilla's tilted front view (SST's straight-on view shows the handle side)
    disp['gui'] = {"rotation": [15, -25, -5], "translation": [2, 3, 0], "scale": [0.65, 0.65, 0.65]}
    small[name] = disp
    dump(f'{OUT}/{M}models/item/{name}.json',
         {"gui_light": "front", "textures": {"particle": "block/dark_oak_planks"}, "display": disp})

def R(rot):
    x, y, z = [math.radians(a) for a in rot]
    rx = np.array([[1,0,0],[0,math.cos(x),-math.sin(x)],[0,math.sin(x),math.cos(x)]])
    ry = np.array([[math.cos(y),0,math.sin(y)],[0,1,0],[-math.sin(y),0,math.cos(y)]])
    rz = np.array([[math.cos(z),-math.sin(z),0],[math.sin(z),math.cos(z),0],[0,0,1]])
    return rx @ ry @ rz   # JOML rotationXYZ

# Custom 0-16 model coords = shield renderer coords + D (in 1/16 units)
D = np.array([8.0, 11.0, 10.0])
def outline_transform(t, left):
    rot = t.get('rotation', [0,0,0]); s = t.get('scale', [1,1,1]); tr = np.array(t.get('translation', [0,0,0]), float)
    d = D * np.array([-1,1,1]) if left else D
    new = tr - R(rot) @ (np.array(s) * d)
    return {"rotation": rot, "translation": [round(v, 3) for v in new], "scale": s}

# ---- outline-only models aligned to the small shield ----
src = load(f'{EO}/{M}models/item/thirdperson/e_shield_banner.json')
els = [e for e in src['elements'] if all(f['texture'] == '#0' for f in e['faces'].values())]
assert len(els) == 2
for name, outname in [('shield', 'small_shield_outline'), ('shield_blocking', 'small_shield_outline_blocking')]:
    disp = {ctx: outline_transform(t, 'lefthand' in ctx) for ctx, t in small[name].items()
            if ctx.startswith(('firstperson', 'thirdperson', 'gui'))}
    dump(f'{OUT}/{M}models/item/merged/{outname}.json', {
        "texture_size": src['texture_size'],
        "textures": {"0": src['textures']['0'], "particle": src['textures']['0']},
        "elements": els, "display": disp})

def special(base): return {"type": "minecraft:special", "model": {"type": "minecraft:shield"}, "base": f"minecraft:item/{base}"}
def using(on, off): return {"type": "minecraft:condition", "property": "minecraft:using_item", "on_true": on, "on_false": off}
def comp(*m): return {"type": "minecraft:composite", "models": list(m)}
def model(m): return {"type": "minecraft:model", "model": m}
enchanted = {"type": "minecraft:condition", "property": "minecraft:has_component",
             "component": "minecraft:enchantments", "ignore_default": True,
             "on_true": using(comp(model("item/merged/small_shield_outline_blocking"), special("shield_blocking")),
                              comp(model("item/merged/small_shield_outline"), special("shield"))),
             "on_false": using(special("shield_blocking"), special("shield"))}
shield_item = {"model": {"type": "minecraft:select", "property": "minecraft:display_context",
    "cases": [{"when": ["on_shelf", "ground", "fixed"], "model": model("item/shield_icon")}],
    "fallback": enchanted}}
for p in [f'{OUT}/{M}items/shield.json', f'{OUT}/1-21-9/{M}items/shield.json', f'{OUT}/26-1/{M}items/shield.json']:
    dump(p, shield_item)

# ---- small totem with EO's outlined 3D model ----
tot = load(f'{SST}/{M}models/item/totem_of_undying.json')['display']
for sub in ['firstperson', 'thirdperson']:
    m = load(f'{EO}/{M}models/item/{sub}/enchanted_totem.json')
    m['display'].update({k: v for k, v in tot.items() if k.startswith('firstperson') or k == 'fixed'})
    dump(f'{OUT}/{M}models/item/{sub}/enchanted_totem.json', m)
dump(f'{OUT}/{M}models/item/totem_of_undying.json',
     {"parent": "minecraft:item/generated", "textures": {"layer0": "minecraft:item/totem_of_undying"}, "display": tot})

# ---- small totem-pop particles ----
shutil.copytree(f'{SST}/{M}textures/particle', f'{OUT}/{M}textures/particle', dirs_exist_ok=True)

# ---- pack.mcmeta / credits ----
mc = load(f'{OUT}/pack.mcmeta')
mc['pack']['description'] = "§d§lEnchantment Outlines §7+ §6Small Shield & Totem\n§7Merged for Shield Status"
dump(f'{OUT}/pack.mcmeta', mc)
with open(f'{OUT}/credits.txt', 'a') as f:
    f.write("\n\nMerged pack: Enchantment Outlines by Tixul + Small Shield & Totem by blobh (Modrinth). "
            "Shield kept as the vanilla shield renderer so the Shield Status mod can recolor it.\n")
print("ok")

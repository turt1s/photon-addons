import json, os, sys, shutil, copy, re, zipfile
from PIL import Image

SRC, OUT = sys.argv[1], sys.argv[2]
shutil.rmtree(OUT, ignore_errors=True); shutil.copytree(SRC, OUT)
BASE = os.path.join(OUT, 'assets/minecraft')

COLORS = {  # enchantment -> (r,g,b)
 'sharpness': (80, 205, 255), 'smite': (255, 215, 40), 'bane_of_arthropods': (255, 50, 50),
 'silk_touch': (235, 245, 255), 'fortune': (50, 255, 90),
 'breach': (255, 130, 20), 'density': (60, 225, 255), 'wind_burst': (200, 255, 245),
 'lunge': (40, 255, 190),
 'infinity': (150, 90, 255), 'mending': (140, 255, 60),
 'multishot': (170, 80, 255), 'piercing': (255, 60, 140), 'quick_charge': (255, 240, 70),
 'riptide': (30, 140, 255), 'channeling': (255, 245, 90), 'loyalty': (60, 255, 150),
}
DAMAGE = ['sharpness', 'smite', 'bane_of_arthropods']; TOOL = ['silk_touch', 'fortune']
GROUPS = [  # (filename substring, priority list)
 ('sword', DAMAGE), ('spear', DAMAGE + ['lunge']), ('axe', DAMAGE + TOOL),
 ('pickaxe', TOOL), ('shovel', TOOL), ('hoe', TOOL),
 ('mace', ['breach', 'density', 'wind_burst']), ('crossbow', ['multishot', 'piercing', 'quick_charge']),
 ('bow', ['infinity', 'mending']), ('trident', ['riptide', 'channeling', 'loyalty']),
]
def group_for(name):
    n = name.replace('.json', '')
    if 'pickaxe' in n: return TOOL
    for sub, g in GROUPS:
        if sub == 'bow' and 'crossbow' in n: continue
        if sub == 'axe' and 'pickaxe' in n: continue
        if re.search(sub + r'$', n) or n.endswith('_' + sub) or sub in n.split('_'): return g
    return None

def norm(ref):
    ref = ref.split(':', 1)[1] if ':' in ref else ref
    return ref

def is_pink(px):
    r, g, b, a = px
    return a in (200, 252, 253) and r >= 245 and b >= 240 and 200 <= g <= 240

_glowtex = {}
def glow_texture(tex):  # tex: 'item/xxx'
    if tex in _glowtex: return _glowtex[tex]
    p = os.path.join(BASE, 'textures', tex + '.png'); ok = False
    if os.path.exists(p):
        im = Image.open(p).convert('RGBA'); ok = any(is_pink(px) for px in im.get_flattened_data())
    _glowtex[tex] = ok; return ok

def normalise_alpha(tex):
    p = os.path.join(BASE, 'textures', tex + '.png')
    im = Image.open(p).convert('RGBA'); px = im.load(); ch = False
    for y in range(im.height):
        for x in range(im.width):
            if is_pink(px[x, y]) and px[x, y][3] != 200: px[x, y] = px[x, y][:3] + (200,); ch = True
    if ch: im.save(p)

def load_model(ref):
    p = os.path.join(BASE, 'models', norm(ref) + '.json')
    if not os.path.exists(p): return None
    return json.load(open(p))

def resolved_textures(ref, depth=0):
    m = load_model(ref)
    if m is None or depth > 20: return {}
    t = {}
    if 'parent' in m: t.update(resolved_textures(m['parent'], depth + 1))
    t.update(m.get('textures', {}))
    return t

def glow_vars(ref):
    t = resolved_textures(ref); out = {}
    for k, v in t.items():
        seen = 0
        while isinstance(v, str) and v.startswith('#') and seen < 10: v = t.get(v[1:]); seen += 1
        if isinstance(v, str) and glow_texture(norm(v)): out[k] = norm(v); normalise_alpha(norm(v))
    return out

made_tex, made_models, stats = set(), set(), {}
def color_texture(tex, ench):
    dst = f'item/enchglow/{ench}/{tex.replace("item/", "", 1)}'
    if dst not in made_tex:
        im = Image.open(os.path.join(BASE, 'textures', tex + '.png')).convert('RGBA')
        c = COLORS[ench]; px = im.load()
        for y in range(im.height):
            for x in range(im.width):
                if is_pink(px[x, y]): px[x, y] = c + (200,)
        op = os.path.join(BASE, 'textures', dst + '.png'); os.makedirs(os.path.dirname(op), exist_ok=True)
        im.save(op)
        mc = os.path.join(BASE, 'textures', tex + '.png.mcmeta')
        if os.path.exists(mc): shutil.copy(mc, op + '.mcmeta')
        made_tex.add(dst)
    return dst

def variant_model(ref, ench):
    gv = glow_vars(ref)
    if not gv: return None
    path = norm(ref)
    dst = f'item/enchglow/{ench}/{path.replace("item/", "", 1)}'
    if dst not in made_models:
        m = {'parent': 'minecraft:' + path, 'textures': {k: 'minecraft:' + color_texture(v, ench) for k, v in gv.items()}}
        op = os.path.join(BASE, 'models', dst + '.json'); os.makedirs(os.path.dirname(op), exist_ok=True)
        json.dump(m, open(op, 'w'), indent=1); made_models.add(dst)
    return 'minecraft:' + dst

def swap(node, ench, counter):
    if isinstance(node, dict):
        if node.get('type') in ('minecraft:model', 'model') and 'model' in node:
            v = variant_model(node['model'], ench)
            if v: node = dict(node); node['model'] = v; counter[0] += 1
            return node
        return {k: swap(v, ench, counter) for k, v in node.items()}
    if isinstance(node, list): return [swap(x, ench, counter) for x in node]
    return node

def chain(sub, group):
    out = sub
    for ench in reversed(group):
        c = [0]; v = swap(copy.deepcopy(sub), ench, c)
        if not c[0]: continue
        out = {'type': 'minecraft:condition', 'property': 'minecraft:component', 'predicate': 'minecraft:enchantments',
               'value': [{'enchantments': ['minecraft:' + ench]}], 'on_true': v, 'on_false': out}
    return out

for d in ['assets', '1-21-9/assets', '26-1/assets']:
    idir = os.path.join(OUT, d, 'minecraft/items')
    for root, _, files in os.walk(idir):
        for f in files:
            if not f.endswith('.json'): continue
            g = group_for(f)
            if not g: continue
            p = os.path.join(root, f); j = json.load(open(p))
            def find(n):
                if isinstance(n, dict):
                    if n.get('property') == 'minecraft:has_component' and n.get('component') == 'minecraft:enchantments': return n
                    for v in n.values():
                        r = find(v)
                        if r: return r
                elif isinstance(n, list):
                    for v in n:
                        r = find(v)
                        if r: return r
            m = find(j['model'])
            if not m: stats[os.path.relpath(p, OUT)] = 'skipped (no enchant condition)'; continue
            new = chain(m['on_true'], g)
            if new is m['on_true']: stats[os.path.relpath(p, OUT)] = 'NO GLOW MODELS'; continue
            m['on_true'] = new
            json.dump(j, open(p, 'w'), indent=1); stats[os.path.relpath(p, OUT)] = 'ok'
for k, v in sorted(stats.items()): print(v, k)
print(len(made_models), 'models', len(made_tex), 'textures')

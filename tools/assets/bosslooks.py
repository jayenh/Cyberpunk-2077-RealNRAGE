# Boss looks (owner 2026-12-10, "kitbash"): every gang head wears an outfit of their own, put together from parts the
# game already ships. No mesh, texture or material of ours: each look is a new appearance in a .app file of ours,
# made from game appearances of the same body:
#   - a BASE appearance gives the body, head, hair, face rig and every animation/binding component;
#   - HIDE: base garments the boss does not wear get chunkMask 0 (the game hides parts of its own outfits this way);
#   - ADD: garment components copied from other game appearances of the same body (another gang, a corpo unit), each
#     with the colour (meshAppearance) it has there, or one named in COLOUR.
# The appearance is then added, by ArchiveXL resource patch, to every character template of the gang for that body,
# under the name rn_boss_<gang>_<m|f>; the boss record (Core/OwnRecords.reds) asks for that name.
#
# Our own code. The source appearances are read from the game at pack time (ctx.extract), so only references and
# names are kept here, never game data.
import copy
import itertools
import json
import os
import re

import wkjson

APP_DIR = "base\\characters\\appearances\\"


def look_name(gang, female):
    return "rn_boss_%s_%s" % (gang.lower(), "f" if female else "m")


# One entry per boss body. Keys:
#   base:      (game .app, appearance name)
#   hide:      regexes on base component names to hide
#   add:       [(game .app, appearance name, regex on component names)] copied as they are there
#   colour:    {regex on component names: meshAppearance} applied after adding
#   templates: regex on the gang's character templates (.ent) that get the look
BOSSES = {}


class Source:
    """One uncooked game .app (WolvenKit JSON): its appearances and the handle table needed to copy parts out."""

    def __init__(self, path):
        with open(path, encoding="utf-8") as f:
            self.doc = json.load(f)
        self.root = self.doc["Data"]["RootChunk"]
        self.handles = {}
        self._index(self.doc)
        self.apps = {a["Data"]["name"]["$value"]: a["Data"] for a in self.root["appearances"]}

    def _index(self, o):
        if isinstance(o, dict):
            if "HandleId" in o and "Data" in o:
                self.handles[str(o["HandleId"])] = o
            for v in o.values():
                self._index(v)
        elif isinstance(o, list):
            for v in o:
                self._index(v)

    def own(self, o):
        """A deep copy with every handle reference replaced by a copy of what it points at, so the result stands
        alone in another file."""
        if isinstance(o, dict):
            if "HandleRefId" in o and len(o) == 1:
                target = self.handles[str(o["HandleRefId"])]
                return {"HandleId": "0", "Data": self.own(target["Data"])}
            return {k: self.own(v) for k, v in o.items()}
        if isinstance(o, list):
            return [self.own(v) for v in o]
        return o


def renumber(o, counter=None):
    """Gives every handle in a finished document its own id, as WolvenKit expects in one file."""
    counter = counter or itertools.count(0)
    if isinstance(o, dict):
        if "HandleId" in o and "Data" in o:
            o["HandleId"] = str(next(counter))
        for v in o.values():
            renumber(v, counter)
    elif isinstance(o, list):
        for v in o:
            renumber(v, counter)
    return o


def comp_name(c):
    return c.get("name", {}).get("$value", "")


def mesh_path(c):
    m = c.get("mesh")
    return m and m.get("DepotPath", {}).get("$value")


def new_cruid(taken, seed):
    # Component ids only need to be unique inside one appearance; keep the game's high-bit form.
    n = (0x1A00000000000000 + (seed * 0x9E3779B1)) & 0x7FFFFFFFFFFFFFFF
    while str(n) in taken:
        n += 1
    taken.add(str(n))
    return str(n)


def make_look(spec, name, load):
    base_app, base_look = spec["base"]
    src = load(base_app)
    if base_look not in src.apps:
        raise SystemExit("bosslooks: %s has no appearance %s" % (base_app, base_look))
    look = src.own(src.apps[base_look])
    look["name"] = wkjson.cname(name)
    pkg = look["compiledData"]["Data"]
    chunks = pkg["Chunks"]
    cruids = pkg.setdefault("CruidDict", {})
    taken = set(cruids.values())
    deps = look.setdefault("resolvedDependencies", [])
    dep_paths = set(d["DepotPath"]["$value"] for d in deps)

    hidden = 0
    for rx in spec.get("hide", []):
        for c in chunks:
            if "chunkMask" in c and re.search(rx, comp_name(c)):
                c["chunkMask"] = "0"
                hidden += 1

    names = set(comp_name(c) for c in chunks)
    added = 0
    for app, donor_look, rx in spec.get("add", []):
        d = load(app)
        if donor_look not in d.apps:
            raise SystemExit("bosslooks: %s has no appearance %s" % (app, donor_look))
        for c in d.apps[donor_look]["compiledData"]["Data"]["Chunks"]:
            if not mesh_path(c) or not re.search(rx, comp_name(c)):
                continue
            c = d.own(c)
            n = comp_name(c)
            while n in names:
                n += "_rn"
            c["name"] = wkjson.cname(n)
            names.add(n)
            c["id"] = new_cruid(taken, len(chunks) + 1)
            cruids[str(len(chunks))] = c["id"]
            chunks.append(c)
            p = mesh_path(c)
            if p not in dep_paths:
                deps.append(wkjson.res(p, "Default"))
                dep_paths.add(p)
            added += 1
        if not added:
            raise SystemExit("bosslooks: nothing in %s/%s matches %s" % (app, donor_look, rx))

    for rx, colour in spec.get("colour", {}).items():
        for c in chunks:
            if "meshAppearance" in c and re.search(rx, comp_name(c)):
                c["meshAppearance"] = wkjson.cname(colour)
    return src, look, hidden, added


def app_root(src, look):
    root = {k: copy.deepcopy(v) for k, v in src.root.items() if k != "appearances"}
    root["appearances"] = [{"HandleId": "0", "Data": look}]
    return renumber(root)


def build(out_dir, ctx):
    if not BOSSES:
        return {}
    game = ctx.extract(r"^(base|ep1)\\characters\\(appearances|entities)\\(gang|corpo)\\[^\\]+\.(app|ent)$"
                       r"|gang_mox_ma\.(app|ent)$")
    cache = {}

    def load(app):
        if app not in cache:
            cache[app] = Source(os.path.join(game, *app.split("\\")) + ".json")
        return cache[app]

    templates = []
    for dirpath, _, files in os.walk(os.path.join(game, "base", "characters", "entities")):
        templates += [os.path.relpath(os.path.join(dirpath, f), game)[:-len(".json")]
                      for f in files if f.endswith(".ent.json")]
    for dirpath, _, files in os.walk(os.path.join(game, "ep1", "characters", "entities")):
        templates += [os.path.relpath(os.path.join(dirpath, f), game)[:-len(".json")]
                      for f in files if f.endswith(".ent.json")]
    templates = sorted(t.replace(os.sep, "\\") for t in templates)

    patches = {}
    per_template = {}
    for (gang, female), spec in sorted(BOSSES.items()):
        name = look_name(gang, female)
        src, look, hidden, added = make_look(spec, name, load)
        app = "realnrage\\bosses\\%s.app" % name
        wkjson.write(out_dir, app, app_root(src, look))
        hits = [t for t in templates if re.search(spec["templates"], t)]
        if not hits:
            raise SystemExit("bosslooks: no template matches %s" % spec["templates"])
        for t in hits:
            per_template.setdefault(t, []).append((name, app))
        print("bosslooks: %s from %s/%s, %d hidden, %d added, %d templates"
              % (name, spec["base"][0].split("\\")[-1], spec["base"][1], hidden, added, len(hits)))

    # One patch file per template: ArchiveXL adds its appearances to that template.
    import looks
    for t, entries in sorted(per_template.items()):
        patch = "realnrage\\bosses\\patch_%s" % t.split("\\")[-1]
        wkjson.write(out_dir, patch, looks.patch_root([looks.entry(n, app, n) for n, app in entries]))
        patches.setdefault(patch, []).append(t)
    return {"resource_patch": patches}

# Data layer step 3: shared looks per gang and body.
#
# The game keeps a gang's looks in several templates per body: base\...\gang__tyger_ma.ent, its ep1 twin
# ep1\...\gang__ep1_tyger_ma.ent, and for some gangs an ep1 template of their own (scavengers, Voodoo Boys). The lists
# mostly match, but not always (the ep1 Wraiths template lacks 9 base looks; the Scavenger and Voodoo Boy ones differ
# a lot). A named member who is promoted to a record using another template lost his face. This module gives every
# template of a gang and body every look of that group, by ArchiveXL resource patches (spike D3: a patch adding a
# named appearance to a gang template). Looks keep their own names; where two templates use one name for different
# looks, the other look is added as rn__<app>__<appearance>. Built by reference to the game's own .app files: no
# meshes or outfits are copied.
#
# Patches only add entries; the game's own looks and their names are untouched.
import json
import os
import re

import wkjson

# Our factions' template names (file name without gang__ / ep1_ and the body).
GANGS = {"6thstreet", "6tstreet", "animals", "maelstrom", "mox", "scavenger", "tyger", "valentinos", "voodoo",
         "wraith", "kurtz_v2", "kurtz_army"}
BODY = re.compile(r"^gang_+(?:ep1_)?(?P<gang>.+)_(?P<body>ma|wa|mb|mba|wba|mm)$")


def entry(name, app, appearance):
    return {"$type": "entTemplateAppearance", "appearanceName": wkjson.cname(appearance),
            "appearanceResource": wkjson.res(app), "name": wkjson.cname(name)}


def patch_root(entries):
    return {"$type": "entEntityTemplate", "appearances": entries, "backendDataOverrides": [], "bindingOverrides": [],
            "compiledData": None, "compiledEntityLODFlags": 0, "componentResolveSettings": [], "components": [],
            "cookingPlatform": "PLATFORM_PC", "defaultAppearance": wkjson.cname("random"), "entity": None,
            "includeInstanceBuffer": None, "includes": [], "inplaceResources": [], "localData": None,
            "resolvedDependencies": [], "visualTagsSchema": None}


def build(out_dir, ctx):
    root = ctx.extract(r"characters\\entities\\gang\\[^\\]*\.ent$")
    groups = {}
    for dirpath, _, files in os.walk(root):
        for f in files:
            if not f.endswith(".ent.json"):
                continue
            m = BODY.match(f[:-len(".ent.json")])
            if not m or m.group("gang") not in GANGS:
                continue
            gang = "6thstreet" if m.group("gang") == "6tstreet" else m.group("gang")
            gang = "kurtz" if gang.startswith("kurtz") else gang
            path = os.path.relpath(os.path.join(dirpath, f), root)[:-len(".json")]
            with open(os.path.join(dirpath, f), encoding="utf-8") as fh:
                apps = fh and json.load(fh)["Data"]["RootChunk"]["appearances"]
            looks = [(a["name"]["$value"], a["appearanceResource"]["DepotPath"]["$value"], a["appearanceName"]["$value"])
                     for a in apps]
            groups.setdefault((gang, m.group("body")), []).append((path, looks))

    patches = {}
    added = 0
    for key in sorted(groups):
        members = sorted(groups[key])
        if len(members) < 2:
            continue
        for path, own in members:
            names = {n: (app, look) for n, app, look in own}
            have = set((app, look) for _, app, look in own)
            new = []
            for other, theirs in members:
                if other == path:
                    continue
                for n, app, look in theirs:
                    if (app, look) in have:
                        continue
                    name = n
                    if name in names and names[name] != (app, look):
                        name = "rn__%s__%s" % (os.path.basename(app)[:-len(".app")], look)
                    if name in names:
                        continue
                    names[name] = (app, look)
                    have.add((app, look))
                    new.append(entry(name, app, look))
            if not new:
                continue
            patch = "realnrage\\looks\\%s_%s" % (path.split(os.sep)[0], os.path.basename(path))
            wkjson.write(out_dir, patch, patch_root(new))
            patches[patch] = [path.replace(os.sep, "\\")]
            added += len(new)
    print("looks: %d templates patched, %d looks shared" % (len(patches), added))
    return {"resource_patch": patches}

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
EP1_DIR = "ep1\\characters\\appearances\\"
G, C = APP_DIR + "gang\\", APP_DIR + "corpo\\"
EG, EC = EP1_DIR + "gang\\", EP1_DIR + "corpo\\"

# Built on the owner's PC from the 2.5 game files (2026-12-10). One line per look on what the boss wears:
# Animals M bare chest, gold-green spandex, red champion belt, neck chain, military boots; F chrome, sport bra, gloves.
# Arasaka red-black ninja harness/boots/gloves; F agent jacket over the ninja. Barghest M elite mask, peaked cap,
# long Kurtz netrunner coat; F black-ops shoulder armour, elite trousers, guard cap. Maelstrom M chrome torso, red
# glasses, head spikes, plate vest; F military vest, oxygen tank, spiked choker. Militech black-ops shoulder plate and
# lit tactical helmet. NCPD M riot helmet in Militech dark with red frame; F black-ops shoulder armour, chrome aviators.
# Scavengers M the butcher in leather and chains; F ep1 raider with holo shields. 6th Street M officer cap, armband,
# military vest, radio; F military jacket, camo, boots, hat. Mox spiked jackets, red leather, spikes (F: Lizzie's boss
# jacket). Tyger Claws red kimono, samurai helmet and oni mask. Valentinos white suits, gold chains, gold shoes.
# Voodoo Boys long coat or silver robe-jacket, netrunner rig. Wraiths skull mask, hooded vest, Wraith-painted pads.
BOSSES = {
    ("Animals", False): {
        "base": (G + "gang__animals_mba.app", "elite__lvl3_05"),
        "hide": [r"^t1_076_mba_tank__basic", r"^s1_004_mb_shoe__sneakers_high"],
        "add": [(G + "gang__animals_mba.app", "_q005__emmerick", r"^(i1_042_mba_neck__chain|s1_053_mb_boot__military)")],
        "colour": {r"^l1_070_mba_pants__loose": "spandex_gold_green", r"^i1_078_mba_belt__champion": "red"},
        "templates": r"\\gang__(ep1_)?animals_mba\.ent$",
    },
    ("Animals", True): {
        "base": (G + "gang__animals_wba.app", "elite__lvl2_03"),
        "hide": [r"^t1_085_wba_tank__clair", r"^s1_022_mb_boot__tactical"],
        "add": [(G + "gang__animals_wba.app", "elite__lvl2_02", r"^(t1_077_wba_tank__sport_bra|g1_010_mba_gloves__fighting)"),
                (G + "gang__animals_wba.app", "elite__lvl2_01", r"^s1_053_mb_boot__military")],
        "templates": r"\\gang__(ep1_)?animals_wba\.ent$",
    },
    ("Arasaka", False): {
        "base": (C + "corpo__arasaka_ma.app", "ninja_blades_elite__lvl3_01"),
        "hide": [r"^t2_117_ma_vest__ninja_harnes_nb"],
        "add": [(G + "gang__maelstrom_ma.app", "maelstrom_ma_05", r"^t2_117_ma_vest__ninja_harness")],
        "colour": {r"^l1_080_ma_pants__ninja_pants": "arasaka_black_red_glossy", r"^s1_072_ma_boot__ninja_boots": "black_red",
                   r"^g1_014_ma_gloves__ninja_gloves": "red"},
        "templates": r"\\corpo__(ep1_)?arasaka_ma\.ent$",
    },
    ("Arasaka", True): {
        "base": (C + "corpo__arasaka_wa.app", "ninja__lvl1_01"),
        "no_params": True,
        "hide": [r"^s1_072_wa_boot__ninja_boots"],
        "add": [(C + "corpo__arasaka_wa.app", "agent__lvl2_01", r"^t2_103_wa_jacket__agent"),
                (C + "corpo__arasaka_wa.app", "cyborg__lvl3_01", r"^s1_053_wa_boot__military"),
                (C + "corpo__arasaka_wa.app", "netrunner__lvl2_03", r"^g1_014_wa_gloves__ninja_gloves")],
        "templates": r"\\corpo__(ep1_)?arasaka_wa\.ent$",
    },
    ("Barghest", False): {
        "base": (EG + "gang__kurtz_army_ma.app", "elite_fast_ranged__lvl3_01"),
        "no_params": True,
        "hide": [r"^t2_153_ma_vest__tactical", r"^i1_102_ma_slot__kurtz_magazine"],
        "add": [(EG + "gang__kurtz_army_ma.app", "netrunner__lvl2_03", r"^t2_158_ma_full__coat_netrunner(_belt)?$"),
                (C + "corpo__generic_ma.app", "security__lvl2_01", r"^h1_065_ma_hat__guard$")],
        "templates": r"\\gang_+(kurtz_v2|kurtz_army)_ma\.ent$",
    },
    ("Barghest", True): {
        "base": (EG + "gang__kurtz_army_wa.app", "soldier__lvl1_09"),
        "hide": [r"^s1_026_wa_boot__heavy"],
        "add": [(C + "corpo__generic_wa.app", "security_lvl1_02", r"^h1_065_wa_hat__guard$"),
                (EG + "gang__kurtz_army_wa.app", "_prevention__lvl2_01", r"^s1_088_wa_boot__military")],
        "colour": {r"^t2_153_wa_vest__armor_shoulders\d*$": "black_ops_01", r"^l1_103_wa_pants__military": "elite",
                   r"^s1_088_wa_boot__military": "elite_paint"},
        "templates": r"\\gang_+(kurtz_v2|kurtz_army)_wa\.ent$",
    },
    ("Maelstrom", False): {
        "base": (G + "gang__maelstrom_mb.app", "strong__lvl3_03"),
        "hide": [r"^t2_021_mb_vest__denim", r"^h1_043_mb_mask__samurai", r"^l1_021_mb_pants__cargo_computer"],
        "add": [(G + "gang__maelstrom_mb.app", "tinnitus_band_mb",
                 r"^(h1_068_mb_mask__glasses|hh_133_mb_cyberware_spikes|i1_120_mb_neck__dogtags|l1_078_mb_pants__militech)"),
                (C + "corpo__arasaka_mb.app", "tank__lvl3_01", r"^t2_079_mb_vest__military")],
        "templates": r"\\gang__(ep1_)?maelstrom_mb\.ent$",
    },
    ("Maelstrom", True): {
        "base": (G + "gang__maelstrom_wa.app", "fast__lvl3_01"),
        "hide": [r"^t2_072_wa_vest__tactic_collar", r"^i1_075_wa_neck__scarf_rogue"],
        "add": [(G + "gang__maelstrom_wa.app", "grunt__lvl1_03", r"^t2_100_wa_vest__military"),
                (G + "gang__maelstrom_wa.app", "fast__lvl3_03", r"^(i1_105_wa_full__oxygen_tank|i1_048_wa_neck__choker_spikes)")],
        "templates": r"\\gang__(ep1_)?maelstrom_wa\.ent$",
    },
    ("Militech", False): {
        "base": (C + "corpo__militech_ma.app", "ranger__lvl2_01"),
        "hide": [r"^h1_052_ma_specs__tactical"],
        "add": [(EC + "black_ops_ma.app", "soldier_lvl2_02", r"^t2_153_ma_vest__armor_shoulders"),
                (EC + "black_ops_ma.app", "soldier_lvl2_01", r"^h2_013_ma_helmet__tactical_lights")],
        "templates": r"\\corpo__(ep1_)?militech_ma\.ent$",
    },
    ("Militech", True): {
        # The game's corpo__militech_wa is a man's body and voice despite its name: the female Militech boss is the
        # Phantom Liberty black-ops woman (tweaks/RealNRAGE/bosses.yaml), whose own kit carries the shoulder armour and
        # lit helmet of the male boss.
        "base": (EC + "black_ops_wa.app", "soldier__lvl2_02"),
        "no_params": True,
        "templates": r"\\corpo__black_ops_wa\.ent$",
    },
    ("NCPD", False): {
        "base": (C + "corpo__ncpd_mb.app", "hwp__lvl3_01"),
        "no_params": True,
        "colour": {r"^h2_011_ma_helmet__riot\d*$": "militech_dark", r"^h2_011_ma_helmet__riot_frame_shield_open": "red2",
                   r"^h2_011_ma_helmet__riot_neck_pad": "black_carbon"},
        "templates": r"\\corpo__(ep1_)?ncpd_mb\.ent$",
    },
    ("NCPD", True): {
        "base": (C + "corpo__ncpd_wa.app", "ncpd_police_wa_01"),
        "add": [(EC + "black_ops_wa.app", "soldier__lvl2_02", r"^t2_153_wa_vest__armor_shoulders")],
        "colour": {r"^h1_007_wa_specs__aviators": "chrome"},
        "templates": r"\\corpo__(ep1_)?ncpd_wa\.ent$",
    },
    ("Scavengers", False): {
        "base": (G + "gang__scavenger_mb.app", "butcher__lvl3_01"),
        "hide": [r"^l1_005_mb_pants__tracksuit", r"^s1_029_mb_sandal__open_top"],
        "add": [(G + "gang__maelstrom_mb.app", "strong__lvl3_02", r"^l1_025_mb_pants__leather"),
                (G + "gang__scavenger_mb.app", "strong__lvl3_03", r"^(s1_034_mb_boot__homeless|i1_090_mb_full__jewlery_necklace)")],
        # All three mb templates use gang__scavenger_mb.app (the ep1 one holds the heavy looks the butcher record uses).
        "templates": r"\\gang__(ep1_)?scavenger_mb\.ent$",
    },
    ("Scavengers", True): {
        "base": (EG + "gang__scavenger_wa.app", "grunt__lvl3_01"),
        "add": [(EG + "gang__scavenger_wa.app", "grunt__lvl3_03", r"^(i1_147_wa_slot__holo_shield|i1_144_wa_slot__knife_calf)"),
                (G + "gang__scavenger_wa.app", "fast__lvl3_03", r"^g1_008_wa_gloves__fingerless")],
        "templates": r"\\gang__(ep1_)?scavenger_wa\.ent$",
    },
    ("SixthStreet", False): {
        "base": (G + "gang__6thstreet_ma.app", "_officer__lvl3_01"),
        "add": [(EG + "gang__scavenger_ma.app", "grunt__lvl3_04", r"^t2_100_ma_vest__military"),
                (G + "gang__6thstreet_ma.app", "_mq008__leader", r"^i1_100_ma_slot__radio_right")],
        "templates": r"\\gang__(ep1_)?6thstreet_ma\.ent$",
    },
    ("SixthStreet", True): {
        "base": (G + "gang__6thstreet_wa.app", "menace__lvl1_01"),
        "hide": [r"^t1_066_wa_full__bodysuit", r"^l1_021_wa_pants__cargo_computer", r"^s1_014_wa_boot__long_spikes",
                 r"^hh_030_", r"^i1_094_wa_slot__knee_pads"],
        "add": [(G + "gang__6thstreet_wa.app", "party_06", r"^t2_115_wa_jacket__military"),
                (EG + "gang__kurtz_army_wa.app", "soldier__lvl1_07", r"^l1_103_wa_pants__military"),
                (G + "gang__6thstreet_wa.app", "party_08", r"^s1_053_wa_boot__military"),
                (G + "gang__6thstreet_wa.app", "party_04", r"^h1_063_wa_hat__military")],
        "templates": r"\\gang__(ep1_)?6thstreet_wa\.ent$",
    },
    ("TheMox", False): {
        "base": (G + "gang__mox_ma.app", "mox5"),
        "hide": [r"^l1_018_ma_pants__stoop_king", r"^s1_007_ma_shoe__velcro_sport", r"^i1_029_ma_neck__spiked_collar"],
        "add": [(G + "gang__maelstrom_ma.app", "grunt__lvl2_05", r"^t2_041_ma_jacket__spiked"),
                (G + "gang__tyger_ma.app", "biker__lvl2_04", r"^l1_025_ma_pants__leather"),
                (G + "gang__mox_ma.app", "mox7", r"^s1_003_ma_shoe__sneakers_spiked"),
                (G + "gang__mox_ma.app", "mox2_1_1", r"^i1_048_ma_neck__choker_spikes"),
                (G + "gang__mox_ma.app", "mox9", r"^i1_101_ma_slot__elbow_pads")],
        # gang_mox_ma.ent is not a character template (appearances only: it spawns no NPC), so the male Mox boss
        # wears the 6th Street man's template, the generic gang man's voice (tweaks/RealNRAGE/bosses.yaml).
        "templates": r"^base\\.*\\gang__6thstreet_ma\.ent$",
    },
    ("TheMox", True): {
        "base": (G + "gang__mox_wa.app", "elite__lvl3_01"),
        "no_params": True,
        "hide": [r"^t2_098_wa_jacket__bomber_jacket", r"^l1_082_wa_skirt__doll", r"^s1_059_wa_shoe__judy"],
        "add": [(G + "gang__mox_wa.app", "lizzies_boss", r"^t2_001_wa_jacket__lizzies_boss"),
                (G + "gang__maelstrom_wa.app", "grunt__lvl1_03", r"^(l1_051_wa_pants__leather|i1_098_wa_wrist__wristband_studs_r)"),
                (G + "gang__mox_wa.app", "elite__lvl3_03", r"^s1_014_wa_boot__long_spikes"),
                (G + "gang__cyberpunk_wa.app", "gang_cyberpunk_wa_11_1", r"^i1_048_wa_neck__choker_spikes")],
        "colour": {r"^l1_051_wa_pants__leather": "red"},
        "templates": r"\\gang__(ep1_)?mox_wa\.ent$",
    },
    ("TygerClaws", False): {
        "base": (G + "gang__tyger_ma.app", "gangster__lvl3_02"),
        "no_params": True,
        "hide": [r"^t1_102_ma_shirt__vest", r"^s1_010_ma_shoe__elegant", r"^hh_062_ma__slick_back"],
        "add": [(G + "gang__tyger_ma.app", "biker__lvl3_03", r"^(h2_009_ma_helmet__samurai|h1_056_ma_mask__samurai|s1_072_ma_boot__ninja_boots)"),
                (G + "gang__tyger_ma.app", "gangster__lvl1_04", r"^t1_088_ma_shirt__kimono")],
        "templates": r"\\gang__(ep1_)?tyger_ma\.ent$",
    },
    ("TygerClaws", True): {
        "base": (G + "gang__tyger_wa.app", "kunoichi__lvl3_01"),
        "hide": [r"^hh_083_"],
        "add": [(G + "gang__tyger_wa.app", "biker__lvl3_05", r"^(h2_009_wa_helmet__samurai|h1_056_wa_mask__samurai)"),
                (G + "gang__tyger_wa.app", "gangster__lvl1_01", r"^t1_088_wa_shirt__kimono"),
                (G + "gang__tyger_wa.app", "biker__lvl3_03", r"^s1_071_wa_boot__ninja_boots")],
        "templates": r"\\gang__(ep1_)?tyger_wa\.ent$",
    },
    ("Valentinos", False): {
        "base": (G + "gang__valentinos_ma.app", "elite__lvl2_05"),
        "hide": [r"^i1_092_ma_belt__harness", r"^s1_040_ma_sandal__cowboy"],
        "add": [(EG + "gang__kurtz_army_ma.app", "_ow__guard_pyramid_01", r"^t2_067_ma_jacket__formal_suit$"),
                (G + "gang__valentinos_ma.app", "grunt__lvl1_01", r"^i1_090_ma_full__jewlery_necklace_long"),
                (G + "gang__mox_ma.app", "mox2_1_1", r"^i1_090_ma_full__jewlery_necklace$"),
                (G + "gang__valentinos_ma.app", "elite_akimbo__lvl3_06", r"^s1_063_ma_shoe__mexican")],
        "colour": {r"^t1_087_ma_shirt__high_collar$": "gold_pattern"},
        "templates": r"\\gang__(ep1_)?valentinos_ma\.ent$",
    },
    ("Valentinos", True): {
        "base": (G + "gang__valentinos_wa.app", "elite__lvl2_06"),
        "hide": [r"^t2_110_wa_vest__high_collar", r"^l1_012_wa_pants__jeans", r"^i1_088_wa_full__gun_harness"],
        "add": [(G + "gang__tyger_wa.app", "gangster__lvl2_03", r"^t2_120_wa_jacket__suit_(01|sleeves_03)$"),
                (G + "gang__valentinos_wa.app", "elite__lvl2_04", r"^l1_081_wa_pants__suit"),
                (EG + "gang__scavenger_wa.app", "grunt__lvl2_03_1", r"^i1_090_wa_full__jewlery(1625|_necklace_08)$")],
        "colour": {r"^t2_120_wa_jacket__suit_sleeves_03$": "oxford_white", r"^s1_063_wa_shoe__mexican\d*$": "gold"},
        "templates": r"\\gang__(ep1_)?valentinos_wa\.ent$",
    },
    ("VoodooBoys", False): {
        "base": (EG + "gang__voodoo_ma.app", "grunt__lvl3_01"),
        "hide": [r"^t2_052_ma_vest__bullet_proof", r"^t2_081_ma_vest__farmer"],
        "add": [(G + "gang__voodoo_ma.app", "shotgun__lvl3_01", r"^t2_101_ma_jacket__long_coat"),
                (C + "corpo__generic_ma.app", "netrunner__lvl2_02", r"^h1_048_ma_cyberware__netrunner"),
                (G + "gang__voodoo_ma.app", "grunt__lvl3_03", r"^i1_071_ma_neck__bone_ladder")],
        "templates": r"\\gang__(ep1_)?voodoo_ma\.ent$",
    },
    ("VoodooBoys", True): {
        "base": (EG + "gang__voodoo_wa.app", "_we_ep1_05_high_rank"),
        "hide": [r"^i1_088_wa_full__gun_harness", r"^i1_105_wa_full__oxygen_tank"],
        "add": [(EG + "gang__voodoo_wa.app", "netrunner__lvl3_01", r"^t2_054_wa_jacket__asian"),
                (C + "corpo__generic_wa.app", "netrunner__lvl1_01", r"^h1_048_wa_cyberware__netrunner"),
                (EG + "gang__voodoo_wa.app", "grunt__lvl2_01", r"^h1_087_wa_specs__eyewear")],
        "templates": r"\\gang__(ep1_)?voodoo_wa\.ent$",
    },
    ("Wraiths", False): {
        "base": (G + "gang__wraith_ma.app", "warrior__lvl3_01"),
        "hide": [r"^hh_035_", r"^h1_050_ma_mask__headkerchief", r"^i1_020_ma_neck__goggles"],
        "add": [(G + "gang__android_ma.app", "ma_bls_ina_se5_07_droid_02", r"^(t2_105_ma_hood__vest|h1_058_ma_mask__skull)"),
                (C + "corpo__militech_ma.app", "tech__lvl2_02", r"^i1_094_ma_slot__knee_elbow")],
        "colour": {r"^i1_094_ma_slot__knee_elbow": "wraith_paint"},
        "templates": r"\\gang__(ep1_)?wraith_ma\.ent$",
    },
    ("Wraiths", True): {
        "base": (G + "gang__wraith_wa.app", "warrior__lvl3_02"),
        "no_params": True,
        "hide": [r"^hh_033_", r"^h1_050_wa_mask__headkerchief", r"^h1_031_wa_mask__hazmat", r"^i1_020_wa_neck__goggles"],
        "add": [(G + "gang__cyberpunk_wa.app", "gang_cyberpunk_wa_05", r"^h1_058_wa_mask__skull"),
                (G + "gang__wraith_wa.app", "grunt__lvl1_01", r"^t2_105_wa_hood__vest"),
                (G + "gang__cyberpunk_wa.app", "gang_cyberpunk_wa_03", r"^i1_094_wa_slot__knee_elbow")],
        "colour": {r"^i1_094_wa_slot__knee_elbow": "wraith"},
        "templates": r"\\gang__(ep1_)?wraith_wa\.ent$",
    },
}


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


def bind_names(c):
    """The components a component hangs from (parentTransform) or is skinned to (skinning)."""
    out = []
    for k in ("parentTransform", "skinning"):
        h = c.get(k)
        if isinstance(h, dict):
            d = h.get("Data", h)
            b = (d.get("bindName") or {}).get("$value")
            if b and b not in ("None", "root"):
                out.append(b)
    return out


def make_look(spec, name, load):
    base_app, base_look = spec["base"]
    src = load(base_app)
    if base_look not in src.apps:
        raise SystemExit("bosslooks: %s has no appearance %s" % (base_app, base_look))
    look = src.own(src.apps[base_look])
    look["name"] = wkjson.cname(name)
    if spec.get("no_params"):
        # Some looks' garment parameter buffers do not survive the WolvenKit round trip: the body then never finishes
        # spawning (seen in game for the seven looks marked no_params). Without it the game fits the garments itself.
        look["parametersBuffer"]["parameterBuffers"] = []
    pkg = look["compiledData"]["Data"]
    chunks = pkg["Chunks"]
    # The appearance also lists its components outside the compiled package; keep that list in step with it.
    comps = look.setdefault("components", [])
    cruids = pkg.setdefault("CruidDict", {})
    taken = set(cruids.values())
    deps = look.setdefault("resolvedDependencies", [])
    dep_paths = set(d["DepotPath"]["$value"] for d in deps)

    hidden = 0
    for rx in spec.get("hide", []):
        found = 0
        for c in chunks:
            if "chunkMask" in c and re.search(rx, comp_name(c)):
                c["chunkMask"] = "0"
                found += 1
        if not found:
            raise SystemExit("bosslooks: nothing in %s/%s to hide matches %s" % (base_app, base_look, rx))
        for c in comps:
            if "chunkMask" in c and re.search(rx, comp_name(c)):
                c["chunkMask"] = "0"
        hidden += found

    names = set(comp_name(c) for c in chunks)
    added = 0
    for app, donor_look, rx in spec.get("add", []):
        d = load(app)
        if donor_look not in d.apps:
            raise SystemExit("bosslooks: %s has no appearance %s" % (app, donor_look))
        before = added
        for c in d.apps[donor_look]["compiledData"]["Data"]["Chunks"]:
            if not mesh_path(c) or not re.search(rx, comp_name(c)):
                continue
            c = d.own(c)
            n = comp_name(c)
            while n in names:
                n += "_rn"
            c["name"] = wkjson.cname(n)
            names.add(n)
            # What it hangs from or is skinned to (a collar or coat-tail rig, a slot) comes along when the base has
            # none of that name: a garment bound to a missing component leaves the body stuck spawning.
            need = [b for b in bind_names(c) if b not in names]
            while need:
                b = need.pop(0)
                if b in names:
                    continue
                rig = next((x for x in d.apps[donor_look]["compiledData"]["Data"]["Chunks"] if comp_name(x) == b), None)
                if rig is None:
                    raise SystemExit("bosslooks: %s/%s: %s needs %s, which is not there" % (app, donor_look, n, b))
                rig = d.own(rig)
                names.add(b)
                rig["id"] = new_cruid(taken, len(chunks) + 1)
                cruids[str(len(chunks))] = rig["id"]
                chunks.append(rig)
                comps.append(copy.deepcopy(rig))
                need += [x for x in bind_names(rig) if x not in names]
            c["id"] = new_cruid(taken, len(chunks) + 1)
            cruids[str(len(chunks))] = c["id"]
            chunks.append(c)
            comps.append(copy.deepcopy(c))
            p = mesh_path(c)
            if p not in dep_paths:
                deps.append(wkjson.res(p, "Default"))
                dep_paths.add(p)
            added += 1
        if added == before:
            raise SystemExit("bosslooks: nothing in %s/%s matches %s" % (app, donor_look, rx))

    for rx, colour in spec.get("colour", {}).items():
        if not any("meshAppearance" in c and re.search(rx, comp_name(c)) for c in chunks):
            raise SystemExit("bosslooks: nothing in %s to colour matches %s" % (name, rx))
        for c in chunks + comps:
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
    # RN_GAME_JSON may name a folder that already holds these files uncooked (the same layout), to save the extract.
    game = os.environ.get("RN_GAME_JSON") or ctx.extract(
        r"^(base|ep1)\\characters\\(appearances|entities)\\(gang|corpo)\\[^\\]+\.(app|ent)$|gang_mox_ma\.(app|ent)$")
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

    def wanted(spec):
        return set([spec["base"][0]] + [a for a, _, _ in spec.get("add", [])])

    patches = {}
    per_template = {}
    for (gang, female), spec in sorted(BOSSES.items()):
        name = look_name(gang, female)
        # The uncooked .app files are large (up to ~190 MB of JSON each): keep only the ones this boss needs.
        for app in list(cache):
            if app not in wanted(spec):
                del cache[app]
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

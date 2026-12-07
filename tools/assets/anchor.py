# Data layer step 4: street life. One small entity of ours, realnrage\street\anchor.ent, that carries the game's own
# idle and pose workspots as components (spike D2: a ganger put into a workspot of a spawned anchor with
# WorkspotGameSystem.PlayInDeviceSimple plays it, and leaves it on SendFastExitSignal).
#
# A workspot only works on the bodies (rigs) it has animations for: the wall smoke is made for women and T-poses a
# man; the car-hood lean is for big men only. So every candidate workspot is read from the game and checked per rig:
# a rig is kept when its animation set holds every idle the workspot loops. Components are named
#   rn_<activity>__<rig>__<n>     e.g. rn_smoke__man_base__1, rn_kneel__woman_base__1
# and the script (Nemesis/StreetLife.reds) looks them up on the spawned anchor by the NPC's body: a missing name
# means "not for this body" and the NPC keeps standing. No animation or workspot is copied: components only point at
# the game's own files.
import json
import os
import re

import wkjson

# Activity -> candidate workspots, best first. Only free-standing ones: a street group stands in the open, so wall,
# bench, bar and car workspots would lean on thin air.
ACTIVITIES = {
    "smoke": [
        r"base\workspots\archetype\dirtboy\dirt__stand__rh_cigarette__01.workspot",
        r"base\workspots\common\ground\generic__stand_cigar__stand_around__01.workspot",
        r"base\cinematics\workspots\female\fa_stand__rh_hold_cigarette__01.workspot",
    ],
    "drink": [
        r"base\workspots\archetype\dirt\common\ground\dirt__stand_ground_can__drink__01.workspot",
        r"base\workspots\common\ground\generic__stand_bottle__drink__01.workspot",
    ],
    "phone": [
        r"base\workspots\common\ground\generic__stand_ground__phone_talk__01.workspot",
        r"base\workspots\common\ground\generic__stand_ground__phone_use__01.workspot",
        r"base\workspots\common\ground\generic__stand_ground__phone_talk__03.workspot",
        r"base\workspots\common\ground\female__stand_ground__check_phone__01.workspot",
    ],
    "squat": [
        r"base\workspots\archetype\dirt\common\ground\dirt__kneel_ground_cigarette__slav_squat__01.workspot",
        r"base\workspots\archetype\dirt\common\ground\dirt__sit_ground__slav_squat__01.workspot",
    ],
    "stand": [
        r"base\workspots\archetype\dirtboy\dirtboy__stand_ground__stand_around__01.workspot",
        r"base\workspots\archetype\dirtboy\dirtboy__stand_ground__stand_around__02.workspot",
        r"base\workspots\archetype\dirtboy\dirtboy__stand_ground__stand_around__03.workspot",
        r"base\workspots\archetype\dirtgirl\dirtgirl__stand__stand_around__01.workspot",
        r"base\workspots\archetype\dirt\common\ground\dirt__stand_ground__stand_around__01.workspot",
        r"base\workspots\archetype\dirt\common\ground\dirt__stand_ground__stand_around__02.workspot",
        r"base\workspots\common\ground\female__stand_ground__stand_around__01.workspot",
        r"base\workspots\common\ground\generic__stand_ground__stand_around__01.workspot",
        r"base\workspots\common\ground\generic__stand_ground__stand_around__02.workspot",
        r"base\workspots\common\ground\generic__stand_ground__stand_around__03.workspot",
        r"base\workspots\common\ground\generic__stand_ground__stand_around__04.workspot",
    ],
    "knife": [
        r"base\workspots\archetype\dirt\common\ground\dirt__stand_ground_knife__show_off__01.workspot",
    ],
    "bat": [
        r"base\workspots\archetype\dirtgirl\dirtgirl__stand_ground_baseball_bat__stand_around__01.workspot",
        r"base\workspots\archetype\dirtgirl\dirtgirl__stand_ground_baseball_bat__stand_around__02.workspot",
    ],
    # Poses for someone held or giving up.
    "kneel": [
        r"base\workspots\common\ground\generic__kneel_ground_lean_front__afraid__01.workspot",
        r"base\workspots\common\ground\big__kneel_ground__kneel_around__01.workspot",
    ],
    "handsup": [
        r"base\workspots\common\ground\generic__stand_ground__afraid__01.workspot",
        r"base\workspots\common\ground\generic__stand_ground__hands_up__03.workspot",
        r"base\workspots\common\ground\generic__stand_ground__scared__01.workspot",
    ],
    "cower": [
        r"base\workspots\common\ground\generic__sit_ground_lean_front__scared__01.workspot",
        r"base\workspots\common\ground\generic__stand_ground__afraid__02.workspot",
    ],
}
# At most this many workspots per activity and rig (the script picks one at random).
VARIANTS = 3
ANCHOR = r"realnrage\street\anchor.ent"

# Animation sets every workspot carries that say nothing about its own idle.
FILLER = re.compile(r"bumps|transitions|^stand_2h_on_sides(_01)?$")
PREFIX = re.compile(r"^(generic_(average_)?(male|female)(_average)?_+|(dirtboy|dirtgirl|dirt|big|ma|wa|fa|male|female)_+)")


def key(name):
    """An animation or animation-set name without its body prefix and with single underscores."""
    k = os.path.basename(name)
    if k.endswith(".anims"):
        k = k[:-len(".anims")]
    k = PREFIX.sub("", k.lower())
    return re.sub(r"_+", "_", k).strip("_")


def walk(node, fn):
    if isinstance(node, dict):
        fn(node)
        for v in node.values():
            walk(v, fn)
    elif isinstance(node, list):
        for v in node:
            walk(v, fn)


def value(v):
    return v.get("$value") if isinstance(v, dict) else v


def idles(tree):
    out = set()

    def fn(n):
        t = n.get("$type")
        names = []
        if t in ("workSequence", "workConditionalSequence"):
            names = [n.get("idleAnim")]
        elif t == "workTransitionAnim":
            names = [n.get("idleA"), n.get("idleB")]
        for v in names:
            v = value(v)
            if v and v != "None" and not FILLER.search(key(v)):
                out.add(key(v))

    walk(tree, fn)
    return out


def rigs(path):
    """The rigs this workspot works on: those whose animation sets hold every idle it loops."""
    with open(path, encoding="utf-8") as f:
        tree = json.load(f)["Data"]["RootChunk"]["workspotTree"]["Data"]
    need = idles(tree)
    out = []
    for entry in tree.get("finalAnimsets") or []:
        rig = value(((entry.get("rig") or {}).get("DepotPath")) or {})
        if not rig or not rig.endswith(".rig"):
            continue
        sets = [key(value(c["animSet"]["DepotPath"])) for c in ((entry.get("animations") or {}).get("cinematics") or [])]
        if need and all(any(n in s for s in sets) for n in need):
            out.append(os.path.basename(rig)[:-len(".rig")])
    return out


def component(cid, name, workspot):
    zero = {"$type": "FixedPoint", "Bits": 0}
    none = {"DepotPath": {"$type": "ResourcePath", "$storage": "uint64", "$value": "0"}, "Flags": "Default"}
    return {
        "$type": "workWorkspotResourceComponent", "deviceWorkspotResourceSync": none, "id": cid, "isReplicable": 0,
        "localTransform": {"$type": "WorldTransform",
                           "Orientation": {"$type": "Quaternion", "i": 0, "j": 0, "k": 0, "r": 1},
                           "Position": {"$type": "WorldPosition", "x": zero, "y": zero, "z": dict(zero)}},
        "name": wkjson.cname(name), "npcWorkspotResourceSync": dict(none), "parentTransform": None, "shouldCrouch": 0,
        "syncSlotName": wkjson.cname("None"), "workspotResource": wkjson.res(workspot, "Default"),
    }


def game_object():
    """A plain gameObject: the anchor has no mesh, no physics, nothing to show."""
    return {
        "$type": "gameObject", "accumulatedTimePasssed": 0, "audioResourceName": wkjson.cname("None"),
        "customCameraTarget": "ECCTV_All", "displayDescription": {"unk1": "0", "value": ""},
        "displayName": {"unk1": "0", "value": ""}, "e3ObjectRevealed": 0, "forceDefeatReward": 0,
        "forceRegisterInHudManager": 0, "hasVisibilityForcedInAnimSystem": 0,
        "hitInstigatorCooldownID": {"$type": "gameDelayID"}, "isDead": 0, "isHighlightedInFocusMode": 0,
        "isScannerDataDirty": 0, "isTargetedWithSmartWeapon": 0, "killRewardDisabled": 0, "lastEngineTime": 0,
        "lastHitInstigatorID": {"$type": "entEntityID", "hash": "0"}, "markAsQuest": 0, "persistentState": None,
        "playerSocket": {"$type": "gamePlayerSocket"}, "prereqListeners": [], "receivedDamageHistory": [],
        "renderSceneLayerMask": "Default", "scanningComponent": None, "sourceShootComponent": None,
        "squadMemberComponent": None, "statusEffectComponent": None, "statusEffectListeners": [], "stimBroadcaster": None,
        "tags": {"$type": "redTagList", "tags": []}, "targetShootComponent": None, "uiSlotComponent": None,
        "visibilityCheckDistance": 16000, "visionComponent": None, "willDieSoon": 0, "workspotMapper": None,
    }


def anchor_root(picks):
    comps = []
    for i, (name, ws) in enumerate(picks):
        comps.append(component(str(5260000000000000000 + 4096 * i), name, ws))
    cruids = {"0": "0"}
    for i, c in enumerate(comps):
        cruids[str(i + 1)] = c["id"]
    return {
        "$type": "entEntityTemplate", "appearances": [], "backendDataOverrides": [], "bindingOverrides": [],
        "compiledData": {"BufferId": "0", "Flags": 7471104,
                         "Type": "WolvenKit.RED4.Archive.Buffer.RedPackage, WolvenKit.RED4, Version=9.1.1.0, Culture=neutral, PublicKeyToken=null",
                         "Data": {"Version": 4, "Sections": 1 + len(comps), "CruidIndex": 0, "CruidDict": cruids,
                                  "Chunks": [game_object()] + [json.loads(json.dumps(c)) for c in comps]}},
        "compiledEntityLODFlags": 0, "componentResolveSettings": [], "components": comps,
        "cookingPlatform": "PLATFORM_PC", "defaultAppearance": wkjson.cname("default"),
        "entity": {"HandleId": "0", "Data": game_object()}, "includeInstanceBuffer": None, "includes": [],
        "inplaceResources": [], "localData": None, "resolvedDependencies": [], "visualTagsSchema": None,
    }


def build(out_dir, ctx):
    paths = sorted({p for c in ACTIVITIES.values() for p in c})
    root = ctx.extract("^(" + "|".join(re.escape(p) for p in paths) + ")$")
    picks = []
    report = []
    for activity, candidates in ACTIVITIES.items():
        per_rig = {}
        for ws in candidates:
            f = os.path.join(root, *ws.split("\\")) + ".json"
            if not os.path.exists(f):
                report.append("  missing in this game version: " + ws)
                continue
            for rig in rigs(f):
                lst = per_rig.setdefault(rig, [])
                if len(lst) < VARIANTS:
                    lst.append(ws)
        for rig in sorted(per_rig):
            for n, ws in enumerate(per_rig[rig], 1):
                picks.append(("rn_%s__%s__%d" % (activity, rig, n), ws))
        report.append("  %s: %s" % (activity, ", ".join("%s x%d" % (r, len(v)) for r, v in sorted(per_rig.items())) or "none"))
    wkjson.write(out_dir, ANCHOR, anchor_root(picks))
    print("anchor: %d workspot components\n%s" % (len(picks), "\n".join(report)))
    return {}

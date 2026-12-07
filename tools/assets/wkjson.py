# Helpers that write WolvenKit 9.1 JSON (CR2W as JSON), which tools/pack.ps1 turns into game files with the
# WolvenKit CLI ("convert d") and packs into RealNRAGE.archive. Our own code; no other mod's files or data.
import json
import os


class Handles:
    """HandleId counter: every handle in one file needs its own id."""

    def __init__(self):
        self.n = 0

    def next(self):
        self.n += 1
        return str(self.n)


def cname(v):
    return {"$type": "CName", "$storage": "string", "$value": v}


def tdbid(v=None):
    if not v:
        return {"$type": "TweakDBID", "$storage": "uint64", "$value": "0"}
    return {"$type": "TweakDBID", "$storage": "string", "$value": v}


def noderef(v=None):
    if not v:
        return {"$type": "NodeRef", "$storage": "uint64", "$value": "0"}
    return {"$type": "NodeRef", "$storage": "string", "$value": v}


def loc(key):
    """A LocalizationString pointing at one of our onscreens secondary keys."""
    return {"unk1": "0", "value": key}


def res(path, flags="Soft"):
    return {"DepotPath": {"$type": "ResourcePath", "$storage": "string", "$value": path}, "Flags": flags}


def doc(root_chunk):
    return {
        "Header": {"WolvenKitVersion": "9.1.1", "WKitJsonVersion": "0.0.9", "GameVersion": 2310,
                   "ExportedDateTime": "2026-12-07T00:00:00Z", "DataType": "CR2W", "ArchiveFileName": ""},
        "Data": {"Version": 195, "BuildVersion": 0, "RootChunk": root_chunk, "EmbeddedFiles": []},
    }


def write(out_dir, depot_path, root_chunk):
    """Writes <out_dir>/<depot_path>.json (depot_path like realnrage\\journal\\jobs.journal)."""
    p = os.path.join(out_dir, *depot_path.split("\\")) + ".json"
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        json.dump(doc(root_chunk), f, indent=1)
    return p


def onscreens(entries):
    """Root chunk of an onscreens localization file: {secondary key: English text}."""
    rows = [{"$type": "localizationPersistenceOnScreenEntry", "femaleVariant": v, "maleVariant": "",
             "primaryKey": "0", "secondaryKey": k} for k, v in entries.items()]
    return {"$type": "JsonResource", "cookingPlatform": "PLATFORM_PC",
            "root": {"HandleId": "0", "Data": {"$type": "localizationPersistenceOnScreenEntries", "entries": rows}}}

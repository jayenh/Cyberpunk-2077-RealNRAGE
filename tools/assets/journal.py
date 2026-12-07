# Data layer step 6: the mod's jobs in the game's own journal and phone (spike D5).
#
# realnrage\journal\jobs.journal is merged into the game's journal by ArchiveXL ("journal:"). It holds
#   quests/minor_quest/rn_job_<type>      one minor quest per job type (bounty, lead, contract, hostage):
#       description, phase "main", objective "go"
#   contacts/<fixer>/rn_street_work       one message thread per fixer, with SLOTS offers, each:
#       s<n>_offer (message), s<n>_reply (choice group: s<n>_yes, s<n>_no), s<n>_ok, s<n>_pass, s<n>_paid (messages)
# The script (Nemesis/Journal.reds) switches these entries on and off by the same paths. Every text is a secondary
# key into our onscreens file (text/<lang>.json); the game cannot change journal text at run time, so the lines are
# written without names (who and where are on the map pin and in RealNRAGE's own menu).
#
# Contacts are the game's own entries, merged by id: their avatar and name are the game's (read from
# base\journal\cooked_journal.journal), so the threads land under the real fixer in the phone.
import json
import os

import wkjson

HERE = os.path.dirname(os.path.abspath(__file__))
JOURNAL = r"realnrage\journal\jobs.journal"
# The game's text languages. A language with its own text/<lang>.json gets its own onscreens file (untranslated
# lines fall back to English); every other language reads the English file, so nobody sees bare keys.
LANGUAGES = ["en-us", "ar-ar", "cz-cz", "de-de", "es-es", "es-mx", "fr-fr", "hu-hu", "it-it", "jp-jp", "kr-kr", "pl-pl",
             "pt-br", "ru-ru", "th-th", "tr-tr", "ua-ua", "zh-cn", "zh-tw"]
# Journal and phone text is fixed when the archive is built: no line may name a gang, district or person, since the
# same line serves every job (the fixers' own names are the game's, on the contact).
NAMES = ["Tyger", "Maelstrom", "Valentino", "Animals", "Voodoo", "6th Street", "Sixth Street", "Moxes", "Scavs",
         "Scavenger", "Wraith", "Barghest", "Kabuki", "Watson", "Westbrook", "Japantown", "Heywood", "Pacifica",
         "Santo Domingo", "Dogtown", "Badlands", "City Center", "Regina", "Wakako", "Padre", "Dino", "Capitan",
         "Hands", "Dakota", "Rogue"]
MAX_LEN = 220
SLOTS = 6
JOBS = ["bounty", "lead", "contract", "hostage"]

# RNFixer order (Core/Street.reds): 1 Regina Jones ... 8 Rogue. (text key, contact id, avatar, name key unk1, name key)
FIXERS = [
    ("regina", "regina_jones", "PhoneAvatars.Avatar_Regina", "1663239980823232512", "LocKey#10891"),
    ("wakako", "wakako_okada", "PhoneAvatars.Avatar_Wakako", "1663243351063937024", "LocKey#10928"),
    ("padre", "sebastian_padre_perez", "PhoneAvatars.Avatar_Padre", "1742991545554321408", "LocKey#10903"),
    ("dino", "dino_dinovic", "PhoneAvatars.Avatar_Dino", "1663234747489468416", "LocKey#10755"),
    ("capitan", "muamar_el_capitan_reyes", "PhoneAvatars.Avatar_Muamar", "1663239042557427712", "LocKey#10875"),
    ("hands", "mr_hands", "PhoneAvatars.Avatar_Unknown", "1663238735752478720", "LocKey#10874"),
    ("dakota", "dakota_smith", "PhoneAvatars.Avatar_Dakota", "1663234478148042752", "LocKey#20076"),
    ("rogue", "rogue", "PhoneAvatars.Avatar_Unknown", "1663240442616102912", "LocKey#34484"),
]


class Nodes:
    def __init__(self):
        self.h = wkjson.Handles()

    def node(self, t, **kw):
        d = {"$type": t}
        d.update(kw)
        d.setdefault("journalEntryOverrideDataList", [])
        return {"HandleId": self.h.next(), "Data": d}

    def msg(self, mid, key):
        return self.node("gameJournalPhoneMessage", id=mid, attachment=None, delay=2, imageId=wkjson.tdbid(),
                         isQuestImportant=0, sender="NPC", text=wkjson.loc(key))

    def choice(self, cid, key):
        return self.node("gameJournalPhoneChoiceEntry", id=cid, isQuestImportant=0, questCondition=None,
                         text=wkjson.loc(key))


def quest(n, job):
    objective = n.node("gameJournalQuestObjective", id="go", counter=0, description=wkjson.loc("rn_job_%s_obj" % job),
                       districtID="", itemID=wkjson.tdbid(), locationPrefabRef=wkjson.noderef(), optional=0, entries=[])
    phase = n.node("gameJournalQuestPhase", id="main", locationPrefabRef=wkjson.noderef(), entries=[objective])
    return n.node("gameJournalQuest", id="rn_job_" + job, districtID="", recommendedLevelID=wkjson.tdbid(),
                  title=wkjson.loc("rn_job_%s_title" % job), type="MinorQuest",
                  entries=[n.node("gameJournalQuestDescription", id="description",
                                  description=wkjson.loc("rn_job_%s_desc" % job)), phase])


def thread(n, key):
    entries = []
    for s in range(1, SLOTS + 1):
        v = (s - 1) % 3 + 1
        p = "s%d_" % s
        entries.append(n.msg(p + "offer", "rn_%s_offer_%d" % (key, s)))
        entries.append(n.node("gameJournalPhoneChoiceGroup", id=p + "reply",
                              entries=[n.choice(p + "yes", "rn_yes_%d" % v), n.choice(p + "no", "rn_no_%d" % v)]))
        entries.append(n.msg(p + "ok", "rn_%s_ok_%d" % (key, v)))
        entries.append(n.msg(p + "pass", "rn_%s_pass_%d" % (key, v)))
        entries.append(n.msg(p + "paid", "rn_%s_paid_%d" % (key, v)))
    return n.node("gameJournalPhoneConversation", id="rn_street_work", title=wkjson.loc("rn_thread_title"), entries=entries)


def journal_root():
    n = Nodes()
    quests = n.node("gameJournalPrimaryFolderEntry", id="quests",
                    entries=[n.node("gameJournalFolderEntry", id="minor_quest", entries=[quest(n, j) for j in JOBS])])
    contacts = []
    for key, cid, avatar, unk, lockey in FIXERS:
        contacts.append(n.node("gameJournalContact", id=cid, avatarID=wkjson.tdbid(avatar), isCallableDefault=1,
                               name={"unk1": unk, "value": lockey}, type="Caller", useFlatMessageLayout=1,
                               entries=[thread(n, key)]))
    folder = n.node("gameJournalPrimaryFolderEntry", id="contacts", entries=contacts)
    root = {"HandleId": "0", "Data": {"$type": "gameJournalRootFolderEntry",
                                      "descriptor": wkjson.res(r"base\journal\descriptor.journaldesc"), "id": "",
                                      "journalEntryOverrideDataList": [], "entries": [quests, folder]}}
    return {"$type": "gameJournalResource", "cookingPlatform": "PLATFORM_PC", "entry": root}


def keys_used():
    keys = {"rn_thread_title"}
    for j in JOBS:
        keys |= {"rn_job_%s_%s" % (j, k) for k in ("title", "desc", "obj")}
    for v in range(1, 4):
        keys |= {"rn_yes_%d" % v, "rn_no_%d" % v}
    for key, *_ in FIXERS:
        keys |= {"rn_%s_offer_%d" % (key, s) for s in range(1, SLOTS + 1)}
        for v in range(1, 4):
            keys |= {"rn_%s_%s_%d" % (key, k, v) for k in ("ok", "pass", "paid")}
    return keys


def text(lang):
    """A language's lines ({} if it has no file yet)."""
    p = os.path.join(HERE, "text", lang + ".json")
    if not os.path.exists(p):
        return {}
    with open(p, encoding="utf-8") as f:
        return {k: v for k, v in json.load(f).items() if not k.startswith("_")}


def check(lang, t, need):
    """Tidy-up rules for every language file: known keys, name-free, no placeholders, not too long, no stray spaces."""
    bad = []
    for k, v in t.items():
        if k not in need:
            bad.append("%s: unknown key %s" % (lang, k))
            continue
        if "{" in v or "}" in v:
            bad.append("%s: %s has a placeholder; journal text cannot be filled in" % (lang, k))
        if lang == "en-us" and any(n.lower() in v.lower() for n in NAMES):
            bad.append("%s: %s names someone or somewhere: %r" % (lang, k, v))
        if len(v) > MAX_LEN or v != v.strip() or "  " in v or not v:
            bad.append("%s: %s is empty, too long or has stray spaces" % (lang, k))
    if bad:
        raise SystemExit("journal text:\n  " + "\n  ".join(bad))


def build(out_dir, ctx):
    wkjson.write(out_dir, JOURNAL, journal_root())
    need = keys_used()
    english = text("en-us")
    missing = sorted(need - set(english))
    if missing:
        raise SystemExit("journal: en-us text lacks " + ", ".join(missing))
    onscreens = []
    translated = []
    english_path = r"realnrage\localization\en-us.json"
    for lang in LANGUAGES:
        t = text(lang)
        check(lang, t, need)
        if lang != "en-us" and not t:
            onscreens.append((lang, english_path))
            continue
        # A line not yet translated falls back to English rather than showing a key.
        rows = {k: t.get(k) or english[k] for k in sorted(need)}
        path = r"realnrage\localization\%s.json" % lang
        wkjson.write(out_dir, path, wkjson.onscreens(rows))
        onscreens.append((lang, path))
        translated.append("%s %d/%d" % (lang, len(t), len(need)))
    print("journal: %d job quests, %d fixer threads x %d offers, %d lines; own text: %s; others read en-us"
          % (len(JOBS), len(FIXERS), SLOTS, len(need), ", ".join(translated)))
    return {"journal": [JOURNAL], "onscreens": onscreens}

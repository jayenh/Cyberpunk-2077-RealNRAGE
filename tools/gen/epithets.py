# Earned titles for nemeses who survive V ("Kenji "Razorwire" Mori, the Scorched"). Written for this mod.
#
# SAVES STORE INDICES INTO THE FLAT LIST (all causes in the order below, each list in order). Only ever APPEND to the
# end of a list that is last in ORDER, or add a new block at the end of ORDER. Never reorder, edit or remove an entry.
# Every title reads after a comma: "<name>, <title>".
ORDER = ["Generic", "Gun", "Blade", "Blunt", "Fire", "Shock", "Toxin", "Hack", "Explosion", "Headshot"]
CAUSE = {"Generic": 0, "Gun": 1, "Blade": 2, "Blunt": 3, "Fire": 4, "Shock": 5, "Toxin": 6, "Hack": 7,
         "Explosion": 8, "Headshot": 9}
E = {}
E["Generic"] = [
    "the Unkillable", "Twice-Buried", "the Returned", "the Revenant", "Second Wind", "the Stubborn",
    "the Unfinished", "Death's Reject", "the Ghost", "Not Yet", "the Lazarus Job", "the Undertaker's Debt",
    "the Bad Penny", "the Comeback", "the Long Grudge", "Still Breathing", "the Leftover", "the Encore",
    "the Patchwork", "the Stitched", "the Rebuilt", "the Recalled", "the Ripper's Masterpiece", "the Restart",
    "the Remainder", "the Survivor", "Nine Lives", "the Cat", "the Cockroach", "the Unburied",
    "the Flatline That Wasn't", "Body-Bag Escapee", "the Second Draft", "the Spare Life", "the Hard Case",
    "the Holdout", "the Afterword", "the Rerun", "the Last Laugh", "the Coffin Dodger",
]
E["Gun"] = [
    "the Bullet-Eater", "Lead-Belly", "the Riddled", "the Perforated", "Swiss Cheese", "the Pincushion",
    "Slug-Catcher", "the Magazine", "Hollow-Point", "the Shot Glass", "Ricochet", "the Target",
    "the Range Dummy", "Full Clip", "the Shell Casing", "Bullet Sponge", "the Bulletproof", "Nine Holes",
    "the Leadmine", "Kevlar Heart", "the Gun-Shy", "the Sieve", "Through-and-Through", "the Slug Collector",
    "the Peppered", "Caliber", "the Grazed", "Buckshot", "the Flinch", "Spent Round", "the Tracer",
    "the Muzzle Flash", "the Unshootable", "Brass", "the Exit Wound",
]
E["Blade"] = [
    "the Scarred", "the Stitched-Up", "Many-Seams", "the Carved", "the Notched", "the Sliced",
    "the Ribbon", "Zipper", "the Filleted", "Paper Cuts", "the Whetstone", "the Unbled", "the Slashed",
    "Cross-Hatch", "the Edge-Walker", "the Gutted", "the Scabbard", "the Sutured", "Thousand Cuts",
    "the Hacked-Up", "the Butcher's Leftovers", "the Graven", "the Etched", "the Split", "the Gash",
    "Razor-Kissed", "the Ripped Seam", "the Opened", "Steel-Bitten", "the Unstabbable", "the Cutlet",
    "the Severed", "Line-Face", "the Scored", "the Blood-Let",
]
E["Blunt"] = [
    "the Unbroken", "Iron-Skull", "the Battered", "the Dented", "the Hammered", "the Flattened",
    "the Bruise", "Glass Jaw", "the Pulped", "the Tenderised", "the Anvil", "the Knucklehead",
    "the Wrecking Ball", "the Concussed", "the Crumpled", "Cracked-Bones", "the Bat Magnet", "Brick-Head",
    "the Punching Bag", "the Stomped", "the Plated", "the Mended", "the Bent", "the Bludgeoned",
    "the Reset", "the Splinted", "the Clubbed", "the Kneecapped", "the Knocked-Down", "the Stands-Back-Up",
    "the Dropped", "the Thick Skull", "the Hardhead", "the Welted", "the Rattled",
]
E["Fire"] = [
    "the Scorched", "the Burned", "the Ashen", "the Cinder", "Smoke", "the Charred", "the Kindling",
    "the Smouldering", "the Ember", "Firewalker", "the Melted", "the Blistered", "the Cooked",
    "Well-Done", "the Phoenix", "the Fireproof", "the Soot", "the Torch", "Burn-Scar", "the Flashpoint",
    "the Singed", "the Toasted", "the Blackened", "the Unburnt", "Wax-Face", "the Kiln", "the Brand",
    "the Scald", "the Firebreak", "the Ash-Eater", "the Furnace", "the Seared", "the Slow Burn",
    "the Ignited", "the Afterglow",
]
E["Shock"] = [
    "the Grounded", "Live Wire", "the Spark", "the Fried", "the Static", "the Shortcircuit", "the Surge",
    "Volts", "the Twitch", "the Lightning Rod", "the Rewired", "the Insulated", "the Arc", "the Jolted",
    "the Fuse", "the Blackout", "Ozone", "the Circuit Breaker", "the Brownout", "Hum", "the Conductor",
    "the Overload", "the Capacitor", "the Zapped", "the Discharge", "Burnt Wiring", "the Earthed",
    "the Galvanised", "the Flicker", "the Ampere", "the Shocked", "the Resistor", "the Buzz",
    "the Crackle", "the Relay",
]
E["Toxin"] = [
    "the Antidote", "the Poisoned", "the Sickly", "Iron-Gut", "the Purged", "the Venomous",
    "the Untainted", "the Rotten", "the Filtered", "the Bile", "the Pale", "the Dregs", "the Spoiled",
    "the Retch", "Green-Gills", "the Fumes", "the Rash", "the Hollow-Cheeked", "the Detoxed",
    "the Unpoisonable", "the Fever", "the Plague Rat", "the Toxic", "the Sludge", "the Blight",
    "the Nauseous", "the Sour", "the Clean Blood", "the Scrubbed", "the Bitter", "the Gasping",
    "the Wheezer", "the Acid", "the Corroded", "the Residue",
]
E["Hack"] = [
    "the Firewalled", "the Rebooted", "the Glitch", "the Patched", "the Rewritten", "Ghost in the Wire",
    "the Corrupted", "the Wiped", "the Backup", "the Restored", "the Encrypted", "the Black ICE",
    "the Bricked", "the Unhackable", "the Static Mind", "the Daemon", "the Debugged", "the Kernel",
    "the Overwritten", "the Rollback", "the Reformatted", "the Flashed", "the Null", "Blue Screen",
    "the Recompiled", "the Airgapped", "the Clean Install", "the Hard Reset", "the Packet Loss",
    "the Ping", "the Lag", "the Trace", "the Signal", "the Bit-Rot", "the Safe Mode",
]
E["Explosion"] = [
    "the Shrapnel", "the Blast", "Fallout", "the Crater", "the Shell-Shocked", "the Detonated",
    "the Debris", "Boom", "the Fragment", "the Rubble", "the Shockwave", "the Ringing", "the Blown",
    "the Scattered", "the Rebuilt Twice", "the Payload", "the Dud", "the Fuse-Walker", "the Demolished",
    "the Wreckage", "the Concussion", "the Splinter", "Ground Zero", "the Aftershock", "the Mushroom",
    "the Pieces", "the Kaboom", "the Big Bang", "the Unexploded", "the Grenade", "the Firecracker",
    "the Blast Radius", "the Mine", "the Ordnance", "the Collateral",
]
E["Headshot"] = [
    "the Headcase", "Hole-in-the-Head", "the Skullcap", "Steel-Skull", "the Lobotomy", "the Brainless",
    "the Third Eye", "the Halo", "the Dome", "the Plated Head", "the Crown", "the Bulls-Eye",
    "the Cranium", "the Bonehead", "the Unthinkable", "the Mind's Eye", "the Head Start",
    "the Second Thought", "the Ventilated", "the Scalp", "the Helmet", "the Brow", "the Head Wound",
    "the Point Blank", "the Iron Brow", "the Forehead", "the Dented Crown", "the Skullplate",
    "the Unmindful", "the Headstrong", "the Missed", "the Near Miss", "the Bad Shot", "the Lucky",
    "the Temple",
]

# Phase 4: NPC consistency

Plan: https://claude.ai/artifact/2Ed8aC8aWf9kDAPcppMiuD. Decisions (owner 19:59): follow the plan's recommendations; named
characters (Claire at the Afterlife...) are never renamed by the mod.

## Step 1: people registry

- `RNPerson` keeps `charID` (the Character record) and `named`. A person is `named` when the NPC's own display name is not
  empty, not "Vendor" and not their shop's name. Named people keep the game's name (`Name()` reads the record's display
  name, falling back to the shop name, never a made-up one). Everyone else still gets a generated name from their id.
- Visit takes the NPC's record id and display name from the shop screen hook and from vendor talk; the log says
  "named character" or "generic vendor" for each first visit so a wrong guess shows up in `gamelog.log`.
- Opinion = like - fear/2. Shop prices follow it: friends (20+) up to 10% off, wronged or frightened (-20 or below) up to 15% more
  (`RNStreetRules.OpinionPrice`, applied in `Hooks/VendorPriceHook.reds` next to the full-heat markup).

## Step 2: memory, talk, rumours, texts, favours

- `RNPerson.memory` flags (RNMemory: Threatened, Helped), `lastHurt`, `lastHelped`.
- V hurting a vendor (HitHook): like -25, fear +20 (once a minute); others in the district: like -4, fear +5 (rumour spread).
- V beating any gang member (Director.KilledByV): people in the district like +2 and remember being helped (once an hour each).
- Opening lines (Nemesis/Talk.reds `Opening`): before their answer, a line by memory: first meeting, threatened, wary (fear 30+),
  helped, friend (like 30+), or a rumour of V's latest kill. 170 new lines in tools/gen/dialogue.py (MemFirst/Threatened/Wary/
  Helped/Friend, RumourV). Never repeat until the pool is used.
- Texts: informants text thanks after V helps their district (15%, once per 12 h); friends (like 40+) ask a favour on a visit
  (25%, once per 36 h): hurt a member of a named faction within 18 h; done = 400 eddies and a text. 47 new text lines,
  chosen by variant index and never the same twice running.
- Named characters are never renamed (step 1).
- Not done: romance (last, optional), settings screen, release polish.

## Safe areas (owner 20:11)

Nothing spawns while V is in a zone the game marks safe (PSM zone Safe: apartments, Lizzie's Bar, the Afterlife and similar):
`RNSpawnSpot.SafeHere`. `Director.TickHunt` returns early (no hunts, camps, rescues, street groups) and `RNSpawnSpot.Find` refuses.
Before this there was no such check. Unverified in game: the log does not say when it skips; a place the game does not
flag as safe will still spawn people.

## Controlled events after a safe place (owner 20:15)

Leaving a safe zone starts a random 15-75 s calm. Any hunt, camp, rescue or street group that starts holds every other new
event for 180 s (`m_nextEventAt`), so a long stay in an apartment never ends in several events at once. One ambush on leaving is
still possible once the calm is over. Active hunts are not affected.

## Hourly world, same average (owner 20:40)

The off-screen world now ticks every game hour (`RNRules.WorldTickHours` 1.0) instead of every 6. Every chance of something happening
(feuds, arrests, deaths, raids, betrayal, infighting, defection) is rolled out of 100 x 6 (`EventSlices`), so over six hours
the average is the same, but events come one or none at a time. Relations drift, resettling, ties, informant tips and the heat
turn stay on the 6-hour beat (`SlowHours`). A long absence is caught up with up to 24 hourly ticks. The dev key (`WorldTickNow`) still runs
a whole old turn at full chances.

Pace control: each hourly tick counts the world events of the last 6 hours (not messages or tips). Fewer than 3: chances x1.5. 10 or more: x0.5.
Otherwise unchanged. This keeps the 6-hour average without long droughts or bursts. Several factions roll each hour, so more than one event
in an hour can still happen.

## Log check 20:45 fixes

- Named detection resolves the character record's display name to text each visit (the NPC's own string was an unresolved
  "LocKey#..." key, so every vendor would have counted as named). Generic titles (vendor, clerk, merchant, dealer, seller, bartender,
  shopkeeper, ripperdoc) never count as names.
- A calm street group leaves after 8 minutes (log: one stayed 17 minutes and held every hunt back).

## One hunt per 5 minutes (owner 20:54)

A hunt that starts holds the next hunt back for 5 minutes (`m_nextHuntAt`), however many are waiting; camps and rescues are
location-based and are not held by it. The dev key `]` clears the wait. The earlier 3-minute event gap was only set by street
groups (the line that should have covered hunts sat in the wrong function): fixed, hunts set it too.

## Load wait, and real-time gaps (owner 20:56)

After a load the director waits (its first tick, plus a 2 s calm) before it may spawn anything; the safe-zone check comes first after that.
All the pacing gaps added today (15-75 s calm, 180 s event gap, 300 s hunt gap, 8 min street group life) now use the engine's real clock
(`RealNow`), not `core.Now()`: game time runs about 2.7x faster than real time (log: 80 game seconds between hunts 30 s apart), so those gaps were
much shorter than meant.

## Floating spawns, second cause (owner 20:57)

Backup, contract squad, specialists, rescue captives and the extra street-group places were put 1-10 m off a spawn point
without checking the navmesh, so some hung in the air. `NemesisDirector.Snap` now moves each onto the walkable mesh (within 6 m and 3 m of the
point's height), else onto the spawn point itself.

## Safe-space fixes (build 17)

- Spawns wait while the zone blackboard reads 0 (unset, right after a load).
- An active hunt is called off after 6 s with V in a safe zone ("hunt called off: V is somewhere safe").

## Opinions fade (4a)

Every 6 game hours (slow tick) like drifts 1 toward 0 (informants keep theirs), fear drops 2, and a person with like 50+ has a 30% chance to pass 2 points of goodwill to one neighbour in their district (like 0-39). Log: "street: goodwill of X reaches Y".

## Settings (4b)

A SETTINGS hub button (below the GANGS / WORLD / CONTACTS row, same size, centred under WORLD; `RNHub.RowDrop()` is its drop in Hooks/HubMenuHook.reds) opens a Settings tab on the mod's screen (saved in the game save): **Event density** (normal / low / high) scales the gaps between hunts (5 min), events (3 min) and street groups by 1x / 2x / 0.6x; **Text pop-ups** ON/OFF hides the on-screen text notice (texts stay in the list).

## Light romance (4c)

A vendor V gets close to (like 70+, 6+ visits) becomes **fond** (`RNPerson.fond`). Fond people: send a warm text about every 2 days at most (25% each 6-hour turn), send a "miss you" text after 5 days without a visit, and greet V warmly at the counter (22 lines). It is only texts and greetings, never forced, and it fades if like drops under 30. Settings > Fondness ON/OFF (default ON) switches it off and drops existing fondness. 60 new lines (TextFond 22, TextMiss 16, MemFond 22). Decision: no scenes, no quests; the plan's fuller romance can be built on `fond` later.

## Homes and refuges count as safe (log 23:06, the owner 13:15)

The default apartment (Megabuilding H10) reports PSM zone 1 (public), so a hunt started there. An indoors (ceiling) check was tried and dropped: covered walkways counted as safe. Now `RNSpawnSpot.SafeHere` is zone 2 **or** the game's own smallest area name for V (District record `EnumName`, e.g. `LittleChina_VApartment`) contains Apartment, Afterlife, Clinic, Lizzie, Hideout or Motel. The log writes `area: <name>` whenever it changes and `safe place: spawns held (zone, area)` while held, so any home the game names differently shows up there and the list can be extended.

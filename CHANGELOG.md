# Changelog

Every update that reached GitHub, newest at the top, oldest at the bottom. Each build is one merged pull request
(or the first commit), with the date it went out. The README shows only the latest builds; this file has them all.
Details of how each system works are in `docs/` (PLAN, PHASE1, PHASE2, PHASE3).

## Build 32 (data layer, unreleased)

Branch `data-layer/build`, on top of Build 31. Not yet tested in game; test plan in `docs/TEST_PLAN_BUILD32.md`.
- Own TweakXL records: copies of the gang-livery vehicle records (`RealNRAGE.Livery.*`) for the mod's gang cars and bikes, so civilian traffic can be plain; `RealNRAGE.Close.*` / `RealNRAGE.Range.*` weapon copies for adapted survivors; `RealNRAGE.Boss.*` boss bodies with the gang's top title. `chrome.yaml` written by `genchrome.py`. `Records.Own: 0` switches the copies off.
- Asset pipeline (`tools/assets/`, `tools/pack.ps1`, WolvenKit CLI): `RealNRAGE.archive` and `.archive.xl` are built and committed. ArchiveXL is required; the installer checks for it.
- Looks: every template of one gang and body shares every look of that group (20 templates, 311 looks, by reference). A promoted member keeps their look; a look missing from a template is dropped.
- Street life (`Nemesis/StreetLife.reds`, `realnrage\street\anchor.ent` with 50 workspots checked per rig): idles for street groups, a kneeling hostage, and giving up (hands up, kneel, cower) under Street Cred presence. Switch 17.
- Props (`Nemesis/Props.reds`): the game's tape, lights, bottles and litter at aftermath scenes and held hideouts near V. Nothing saved. Graffiti left out.
- Journal jobs (`Nemesis/Journal.reds`, `realnrage\journal\jobs.journal`): minor quests with quest pins for leads, bounties, contracts and hostages; a "Street work" thread under each fixer with reply choices and the payment line. Only fixers already in the phone are used. Saved state is Int32 arrays only. Switch 18.
- Languages: journal and phone lines reach all 19 game languages (English fallback); `docs/LOCALIZATION.md`. Line checks in `journal.py` and `gendialogue.py`.
- Dev keys `rn_dev_fixer_job`, `rn_dev_scene`, `rn_dev_hostage`, `rn_dev_surrender`.
- After the first play test (19:31): `RNLivingCity.StoryBusy` ignores our own `rn_job_*` quests (the tracked lead quest kept the camp from spawning at its own hideout); `RNJobs.OnlyLead` closes the other lead quest when another lead is tracked; street-life poses end on combat or a hit, not on the hostile attitude every street ganger has from spawn (the end reason is now logged); gang traffic: 40% bikes with one rider (two riders always meant a car before), every 150 s at 50% (was 240 s, 35%), and a log line when nothing could come; chrome.yaml and rules.yaml car lists use `t"..."` entries so TweakXL accepts them; CONTACTS > LEADS can drop one lead or every untracked lead (with confirmation; drops its journal quest and fixer bounty); news at vendors is free; every heat change is logged (`heat: Gang a% -> b% (why)`; laying low only on a stage change).
- Jobs and their target (James 20:43, no time limit): `Director.WatchJobs` checks every open job each tick (`RNJobRules.Outcome`, self-tested). Target still free: the job stays (promoted, demoted, new hideout: the pin follows). Joined V's crew or killed by V another way: done, and a fixer's bounty pays. Killed by anyone else, arrested, betrayed, died off-screen, record gone: failed, with a text from the fixer ("Somebody got there before you. Job's off.") or "Lead gone cold" for V's own leads. A hostage job fails only if the hostage dies.
- Questioning keys (James 20:44, 21:00): Interrogate is a tap and Jack in a hold (0.4 s, timed by the mod) of the game's crouch toggle (C by default; F is loot, T the phone, Q melee, E cyberware). V crouches too; C again stands. Only listened to while the prompts are up. The fear panel shows the player's own crouch key; "Ask" is now "Interrogate". The loot prompt on a downed ganger now shows at once (James 21:02; `Talk.HoldLoot: 1` brings back the hold until questioned).
- Play test 22:00: questioning moved from C to 5 (the game's Keyboard_5 action, free on foot; keyboard only). Gang traffic joins the game's own traffic lanes (`AIVehicleJoinTrafficCommand`; `Street.TrafficJoinLanes 0` goes back to drive-to-point), as bikes cut corners and went off-road. Any hit by V on a gang-traffic car, bike or rider (melee too) turns its riders on V at once; only a gunshot did before.
- Ordinary-kill heat cap raised to 5 points per gang per real minute (James 22:14): 1% a minute at Normal (was 0.8%).
- Civilian bikes in traffic (James 22:09): the game's own traffic mix lives in world data and can't be edited, so the mod adds them: a roll every 60 s at 50%, at most 3 near V, a plain bike (Kusanagi, Arch, Apollo) with a civilian crowd rider on a lane out of sight 50+ m away, handed to the game's traffic (`AIVehicleJoinTrafficCommand`, same lanes and lights as civilian cars), removed once 220 m away. None in safe places, combat or story scenes. `Traffic.CivBike*` in rules.yaml (`CivBikes: 0` off); self-tested; a rider record that can't get on a bike is dropped.
- Enemy cooling smaller and capped (James 22:09): downing a member of a gang cools the gangs at war with them by 1% (named member killed), 0.5% (ordinary killed or anyone only downed) at Normal, at most 1% per gang per real minute (was 2% a kill, 1.5% a down, no cap: four Tyger Claws took 8% off Maelstrom). Fast doubles these, Slow is 0.6x. `Heat.EnemyCool*` in rules.yaml; a trimmed drop logs `enemy cooling capped this minute`.
- Gang traffic more noticeable (James 22:04): a roll every 90 s at 60% (was 150 s at 50%, about 24 an hour instead of 12), starting from 40 m out of sight (was 70 m). Ramming rule: two bumps from V's vehicle within 15 s turn a gang car's riders on V (`Hooks/BumpHook.reds`, `RNGangTrafficRules`, self-tested; `Street.TrafficRam*`). Below heat stage 2 they still leave V alone unless hit or rammed.
- Fixer offers capped (James 20:51: a second job came from the same fixer before the first was done): one fixer job open at a time (offered and unanswered, or taken and not done; `Jobs.MaxOpen` 1), an unanswered offer lapses after 4 game hours as if V passed (`Jobs.OfferExpireMinutes` 240, no penalty), 90 game minutes between any two offers (`Jobs.GapMinutes`), at most 3 a game day (`Jobs.MaxPerDay`), and a fixer rests 3 game hours after a job ends or is passed (`Jobs.FixerCooldownHours`). `RNJobRules.Block`, self-tested; a held-back offer logs `jobs: offer skipped, <why>`. Passing (or letting it lapse) leaves the target as a plain lead with no bounty. The dev key F6 ignores the caps and logs what they would have done.
- Play test 20:25: a tracked lead's camp is placed by `Director.CampPoll` once a real second, from `Camp.SpawnDistance` 150 m when the spot is out of sight or behind V, or in view from 100 m off (`Camp.InViewMinDistance`), or after `Camp.WaitSeconds` 20 at the latest; the old "go away first" arming and the 10-second tick with its 3-minute gap after hunts are gone (a fixer's target V walked straight to never came). Group members get spots 1.5 m apart (`SpreadSpot`; two had spawned inside each other). Camp members are hostile but unaware (the game's detection decides) and take street-life idles (`RNStreetLife.Camp`, kind 3). Tracking a lead again while their camp is out re-opens the job quest (it was lost, so beating them closed nothing).
- Heat scale check (James 19:50): gains and cooling are exactly 1x / 5x / 10x slower than the old 1-100 bar at fast / normal / slow (rules `RNHeatRules.BarSize`, `UnitsPerPoint`, self-test, one start-up log line per speed). Fixed: heat seeded from an older save's history ignored the speed (always fast-scale); an ordinary kill's rare/elite extra was lost to the round-up in the halving; GANGS shows heat to 0.1%. Cooling (every way down) has its own softer scale, `Heat.CoolFast/CoolNormal/CoolSlow` 10 / 5 / 3 units a point: 1x / 2x / about 3.3x slower than the old bar.
- From a friend's play test log (older build): ordinary kills add `Heat.OrdinaryKill` fear (1, +1 rare/officer, +2 elite; at most `Heat.OrdinaryKillCapPerMinute` 4 per gang per real minute); `Track` no longer moves a lead's hideout when V is within 200 m (it moved Sideswipe #2 -> #7 -> #2 and made untracked leads read "right where V is" then jump), and a lead arms when its hideout is out of V's sight as well as 140 m off; gang traffic riders are hostile only at `Street.TrafficHostileStage` 2 or a contract; a lead dropped by the 8-lead cap is announced and its journal job dropped; `hunt: skipped because ...` lines (story objective, nobody with a grudge, gang pool full).

## Build 31 (Living City, unreleased)

Branch `living-city/lc1`. Full description and decisions in `docs/LIVING_CITY.md`. Not yet tested in game.
- New `Core/LivingCity.reds` (system `RNLivingCity`): news, district reputation, Street Cred presence, backup radio, turf-led street groups, night shift, wakes, aftermath scenes, recognition, adaptive tactics, private contracts and debts, gang-aware NCPD with tip-offs, corp crackdowns. Seventeen switches in CONTACTS > Settings.
- Jack-in odds depend on V's Intelligence and cyberdeck (`RNJackSkill`).
- Event kinds 46 to 51 (Wake, Raid, Crackdown, TipOff, PrivateContract, BackupCalled). New saved arrays are capped and start empty.
- "will remember you" shows for rank 2+ only. Dev keys `rn_dev_headline`, `rn_dev_contract`, `rn_dev_raid`.
- `rules.yaml` gets `RealNRAGE.LC.*` tunables.
- Quest-aware gate: hunts, lead camps and street groups wait only while V is on an active main or side quest objective (`RNLivingCity.StoryBusy`).
- Crew come on 60% of hunts, as a text in their gang's voice (13 pools in `tools/gen/dialogue.py`), 10 s before they spawn. Gangers who cloak and escape survive without a roll and adapt.
- Vendors greet V unprompted from the talk prompt (the interaction-layer hooks never fire for vendors); subtitle names are resolved.
- Respec runs the game's own `ResetNewPerks` and `ResetAttributes` (with its `CanSellNewPerks` check). A fixer lead is never the member just downed. Fear panel hints wrap. No hunts or prompts while V is a replacer (Johnny). News no longer reports step-ups. SETTINGS has a page bar.

## Build 30 (2026-12-06): faster ticks, smaller saves, dead code removed

From the code review of 2026-12-06 (safe wins only; no saved fields added or removed).
- Bug: `PruneDead` ran when the news feed size was a multiple of 20, but the feed is capped at 150, so pruning stopped for good once it filled and off-screen deaths piled up in the save. It now runs every 20 new events (a counter) and once on load. The news check is one gathered id list instead of a feed scan per record.
- `EnsureRoster` counts every rank of a gang in one pass (`RealNRAGESystem.SeatCounts`) and keeps the counts up to date, instead of a full pass over the records for each `CountAt` (about 140 per 10-second tick).
- Names and nicknames are cached on the record (not saved; `ClearNameCache` when a crew member's name faction changes). `PickName` builds candidate names from the lists it already fetched instead of rebuilding three 100-name lists per comparison.
- The downed-ganger and vendor talk prompts share one 4 Hz poll and one look-at query (`NemesisDirector.PollPrompts`).
- `RNLooks` holds at most 96 loaded templates, oldest let go first.
- `NemesisRecord.ServesIn(gang)` replaces nine copies of the same member filter.
- The street rules self-test no longer runs twice at load.
- Self-test `rank 3 needs 25` used the pre-Build 28 heat scale (0 to 100) and failed on every start since Build 28 (seen in the 22:20 log); it now checks 25% via `HeatPct(25)`. Game logic was already right.
- Removed unused code: `ConfirmDead`, `StreetTurnsHostile`, `WasBurned`, `NewRecord` (the Phase 0 spike maker), `HuntFreq`, `ShowSeconds`, `RNFate.Defected`, `HitMin`, `HitMax`, `StreetAngerLimit`, `DimRed`, `Header`, `RNScreenOpen`, `HubId` and `HoldSeconds` (downed and talk), `InNews`; the shot listener of the downed prompt (shots stopped adding fear in Build 27); unused fields `hitK`, `hitGained`, `m_driveBike`, `m_nextTargetAt`, `m_rescueCrewId`, `m_streetCrowded`, `m_shots`, `m_pressedAt`, `m_content`.

## Build 30 (2026-12-07): nobody stands on the road

- James 23:58: gangers were spawning on roads and standing there. New `RNSpawnSpot.OnRoad` (a short path through the point meets one of the game's traffic lanes, the probe `RoadNear` already uses) and `OffRoadPoint`. Spawn spots from `RNSpawnSpot.Find` (hunts, street groups, clashes), camp spots (`StreetLevel`) and snapped backup points must be off the road. Riders who get out of a gang car for a street clash, or never got in, and are on a road walk to the nearest walkable point off it (`AIMoveToCommand`, log `off road:`). Hunters arriving by car are left to go for V.

## Build 29 (2026-12-06): hunts stay out of apartments

- Log 17:27 (James): Thor's hunt spawned outside V's default apartment (Megabuilding H10) and walked in, because the game reports that flat as zone 1 and plain "LittleChina". `RNSpawnSpot.SafeHere` now also counts the game's own safe interior area (`SafeAreaManager.IsPointInSafeArea` together with `IsEntityInInteriorArea`, the check its crowd AI uses). The area and safe-place log lines print the new flag (`safe interior true/false`) so it can be confirmed.

## Build 28 (2026-12-06): fixers pass on gang jobs, heat speed, vendor voices

- Fixer layer: when V hurts a gang's enemy, the gang's job (the lead and its reward) now reaches V as a text from the fixer of the district V is in, not from the gang. Regina Jones Watson, Wakako Okada Westbrook, Padre Heywood, Dino Dinovic City Center, El Capitan Santo Domingo, Mr. Hands Pacifica and Dogtown, Dakota Smith the Badlands, Rogue anywhere else. Each has 8 lines in their own voice (`FixerRegina` etc. in tools/gen/dialogue.py). New text kind 23; the old gang-sent kind 11 still reads for old saves.
- Heat speed setting (CONTACTS > Settings): fast, normal, slow. City-wide heat is stored on a fixed bar of 1000 units (0.1 percent each) and shown as a percentage, so the bar never changes and switching speed keeps the percentage. The setting only scales each gain and cooling step: 1000 / bar size (100, 500 or 1000) = 10, 2 or 1 units per point. Stages at 10, 25, 45 and 70 percent, contract at 90, lifted below 70. District standing stays 0 to 100. Older saves (0 to 100) are converted once on load (x10, same percentage).
- Named vendors have private line pools (Viktor, Claire, Misty, Yoko) and the generic vendor lines got Night City slang.

## Build 27 (2026-12-06): calmer hunts, safer interrogation, tidier leads

- RNSpawnSpot.Busy: a dialogue or scene (scene tier 2+) or a shop area (name contains Shop, Store, Clinic or Vendor) holds back hunts, camps and street groups, and for 30 s after.
- Interrogation: hits and shots no longer add fear (a downed ganger dies to anything); aiming and chrome do. The panel hint says so.
- Snap (backup and squad placement) needs the point to be level with the spot, under the same cover and a short walk away; street clash points must be reachable from V.
- Named vendors (Viktor, Claire, Misty, Yoko) have 16 private pools each (refusals, price, news intro, leads, memories, rumours); `RNLines.Voice(who, generic)` swaps pools, so nobody else uses them and they use no generic lines.
- Generic vendor lines (about 137) rewritten with Night City slang (choom, preem, gonk, eddies, flatline, chrome); placeholders and meanings unchanged.
- Leads: `Leads.Max` 8, `Leads.ExpireGameHours` 24, one faction-sent lead per faction per game hour; new persistent field `leadAt` on records.
- Named shop owners Viktor, Claire, Misty and Yoko: first-meeting and refusal pools (generated, `tools/gen/dialogue.py`).
- Hub row top 1370 to 1450.

## Build 26 (2026-12-06): crew recruiting, Arasaka and Barghest cars

- New **[1] Recruit** hint on a downed named ganger: a low, fear-based chance (RNStreetRules.RecruitPercent, 6% at most) to join V's crew; one offer each; a refusal costs fear.
- Crew cap is 4 (RNStreetRules.MaxCrew), also for defection after sparing.
- Lead and reward notices stay up at least 14 s.
- Car lists: Arasaka (Columbus, Cortes Arasaka records), Barghest (plain Colby, Supron, Quartz).
- Vendor talk: the choice refresh after a talk is off by default (`RealNRAGE.Talk.RefreshChoices`), after a crash opening a vendor's inventory.

## Build 25 (2026-12-06): faction vehicles, no overlapping spawns

- Militech, Mox and NCPD have their own car lists in rules.yaml (`RealNRAGE.Cars.Militech`, `.Mox`, `.NCPD`); before, they used the civilian default list. Arasaka and Barghest still use it.
- Backup gangers spawn on an evenly spaced ring 3 to 4 m around the nemesis (was a random offset up to 3 m, which could land on him or on each other).

## Build 24 (2026-12-06): hunt timing and a pool of two per gang

- After a hunt starts: a cooldown in game minutes, then the next hunt starts at a random moment within the next window of real minutes, then repeat. New Settings > Hunt frequency: frequent 5, normal 10, infrequent 20 (Hunts.MinutesFrequent / Normal / Infrequent) for both. Event density no longer changes hunts.
- The same member cannot hunt again until Hunts.MemberGapGameMinutes (60 at normal, half at frequent, double at infrequent) after their last hunt began.
- Each gang lets two members hunt at once (Hunts.PoolPerGang); the rest queue, oldest first (`queuedAt` on the record), and go to the back after a hunt. Hunters already out count against the two.
- A member standing in a street group is never sent as a hunter. Seats, returns and street presence are unchanged.

## Build 23 (2026-12-06): README rewrite, civilian traffic, longer notices

- Civilian traffic clean-up: `Core/TrafficTweak.reds` (a TweakXL tweak) makes gang-livery vehicle records look like their plain twins, so civilians never drive gang-liveried cars or bikes. Off switch: `RealNRAGE.Traffic.CleanGangLivery: 0` in rules.yaml.
- On-screen notices stay up 2 seconds longer (7 to 16 s).
- README rewritten: Latest changes, a Features section (updated every build), Requirements, Installation with the installer, Settings, Reporting a problem.
- The traffic census log line now includes each vehicle record's affiliation.

## Build 22 (2026-12-06): camps on open ground

- A lead's camp is placed on open ground at about V's level (no roof above, within 6 m of V's height), searched on rings round the hideout, and the hideout moves there. Found from a friend's log: the camp stood inside or on top of a building and nobody was visible.
- The log line `camp spot:` shows the hideout, the snapped point, the chosen point and whether each is street level.

## Build 21 (2026-12-06): headers, sent leads, war presence

- Notices about a gang start with its name as a header line; faction texts too.
- A lead a faction sends (a job for hurting its enemy) now shows in LEADS with the sender and a reward, paid once when the target is beaten or killed.
- Street groups are more frequent where a gang at war has a presence (Street.WarBoostPercent 160, WarPickPercent 65, WarCooldownPercent 60 in rules.yaml).
- Driving test keys are F2 and F7. Roads are found by probing the game's traffic lanes (the police road info is empty unless police are active).
- Vehicles (Settings > Gang vehicles): hunts (25%), clash rivals (20%, 50% at war) arrive by car or bike from a lane out of sight; gang cars with two gangers drive the roads near V (every 4 min, 35%). Percentages in rules.yaml. Civilian traffic census in the log ("traffic census:").
- CONTACTS is five paged boxes: crew, people, leads, deals, messages. Left and right pairs are equal; pad: left/right pages, LT/RT changes box.
- Settings > Respec V: refunds every perk and attribute point (asks first).

## Build 20 (2026-12-05): Phase 5, data layer plus script

- TweakXL data layer (r6/tweaks/RealNRAGE): war bands per gang, hostile rival pairs, police neutral to them, per-faction car lists and the density and clash numbers. TweakXL is optional: the script has the same numbers built in.
- Street-group clashes follow the war state (65% when at war, 30% otherwise); at war both sides are put in their war bands so the game's AI fights.
- Gang cars at the kerb, experimental, off by default (Settings > Gang vehicles).
- Details and what is not built: docs/PHASE5.md.

## Build 19 (2026-12-05): Phase 4 complete

- Opinions fade (like toward 0 by 1 and fear by 2 each 6 game hours; informants keep their like) and goodwill spreads between neighbours.
- SETTINGS hub button and tab: event density (normal/low/high), fondness ON/OFF, text pop-ups ON/OFF, all saved.
- Light fondness: close vendors send warm and "miss you" texts and greet V warmly (60 new lines). No scenes, nothing forced.

## Build 18 (2026-12-05): spikes removed

- The Phase 0 spike code (`Spikes/`, the F2/F7 spawn keys, the downed-NPC reports) and the Phase 5 TweakXL spike file are gone. The mod no longer needs or reads TweakXL. Nothing else changed.

## Build 17 (2026-12-05): safe-space fixes

- **Hunts hold until the game reports V's zone.** Right after a load the zone reads "unset"; nothing spawns until it reports a real one (a hunt used to start while V was already in an apartment).
- **Hunters give up in a safe place.** If V stays in a safe zone (apartment, Lizzie's, the Afterlife) for 6 seconds, an active hunt is called off, so a hunt that started in the corridor no longer follows V indoors.
- The hunt log line now shows V's zone at start (2 = safe).

## Build 16 (2026-12-05): Phase 4 start, spawn safety, pacing

- **Phase 4 begins: people remember V.** Named characters (Claire at the Afterlife and others) keep the game's own name; only unnamed vendors get generated names. Vendors remember being hurt or helped (word spreads through the district), set prices by opinion (friends up to 10% off, wronged up to 15% more), and open with a line that fits what they remember. 170 new non-repeating lines.
- **Texts and favours.** Informants text thanks; friends ask a favour (hurt a named faction within 18 hours, 400 eddies) and pay. Texts show "Text from NAME" over the message, wrap to a narrow block, stay up 5 to 14 seconds and play the phone sound. 47 new lines.
- **Spawns.** Street groups spawn 32-55 m away and camps at 110 m (the ground was not loaded further out); backup, squads and street members are snapped onto the navmesh (some hung in the air). Nothing spawns in game-safe zones (apartments, Lizzie's, the Afterlife), for 2 seconds after a load, or for 15-75 seconds after leaving a safe place.
- **Pacing.** One hunt at most every 5 minutes, any event start holds the next for 3 minutes (all in real time), calm street groups leave after 8 minutes. The off-screen world ticks hourly with each chance divided by 6 and a self-correcting pace, so the average is unchanged but events come one at a time.
- **Dev key** PgUp (`rn_dev_text`): a test text from a vendor.

## Build 15 (2026-12-05): hub button spacing

- GANGS / WORLD / CONTACTS buttons spaced about 105 apart and centred in the empty band above SKIP TIME (the button art draws about 495 wide whatever size is set, so the earlier gaps vanished).

## Build 14 (2026-12-05): characters, infighting, queues, vendor names

- **Hub buttons** placed by their own margins on a canvas (a horizontal panel drew each button as wide as slot plus gap, so
  they touched): 410 wide, 70 apart, centred between SKIP TIME and DATABASE.
- **Vendors have names** (made from their id, nothing saved): CONTACTS lists "Hana Mori, Clothing Vendor". Leads no longer say
  "a None hideout" once their hideout was cleared.
- **An emptied gang draws its head out**: when ranks 2 to 4 have nobody active (hidden survivors count as absent), the head
  may hunt V without a lead or the last heat stage.
- **Returning survivors act in character**: by temper and loyalty they either hunt V at once (no truce, postponing or
  warning) or quietly take their seat back; ambitious ones come back a rank higher.
- **Infighting** in gangs, off-screen, more likely at the bottom (12 / 8 / 4 / 2 % per world turn by rank): the loser drops a
  rank and someone from below steps up; nobody dies and nobody drops from the bottom rank. Heads are never part of it.
- **Characters change**: beatings, cheated deaths, infights, feuds and a tie's death shift temper, loyalty and ambition.
- **Heads are untouched by world events that don't involve V** (arrests, feuds, off-screen deaths, betrayal).
- **Handing over a crew member**: 25% chance the gang kills them for good; if the old gang's bottom rank is full they queue
  for a place, with a message when they queue and when they join.
- Making sure of a body rolls survival silently; hunts wait while a street group is about; plan: local AI and voice dropped,
  Phase 4 is NPC consistency.

## Build 13 (2026-12-05): spacing, hunts and street groups, no sure deaths

- **Hub buttons** GANGS / WORLD / CONTACTS: 410 wide with 45 gaps, centred between SKIP TIME and DATABASE, so they no
  longer touch each other or DATABASE. The menu content is centred in the menu space.
- **A hunt waits for the street group**: no hunt starts while a street group the mod spawned is about, so a hunter
  squad and a street group no longer fight each other on arrival. Gangs already in the world are left alone.
- **Making sure of a body still rolls survival**: standing over a body used to settle it as dead with an "is dead"
  message; it now rolls survival silently like every other kill, so nobody is ever sure to be dead and V is told nothing.
- Tried and removed: showing the game's personal link cable on V's wrist before a jack-in result (the cable could not be
  shown without a device and broke jacking in). A real jack-in animation stays on the backlog.

## Build 12 (2026-12-05): spawn spots, CONTACTS button, jack-in odds

- **Spawn rework.** Hunters, street groups and rival clashes now appear on V's own level, under the same kind of cover as V,
  out of sight, with a walkable route to V, and never inside a building above or below. The direction is random all
  round V; behind V is only a fallback.
- **CONTACTS button** on the main menu hub: GANGS, WORLD, CONTACTS, in that order.
- **Jack-in is harder**: intel chance 55% minus 8% per rank (minimum 15%). Burnout still gives no intel.
- **No spoilers**: the "is down, not out" message after a beating is gone.
- **Loot stays hidden** while the fear panel still offers a question after a refusal, and returns once the interrogation is done.
- README and docs: this changelog, builds split in the README.

## Build 11 (2026-12-05, PR #10): a living world

- Fights V witnesses between factions count: they sour relations, show in WORLD as BRAWL and can name a lead.
- Street groups come more often, sometimes with a rival gang arriving to fight them.
- Nobody is sure to be dead: even certain kills roll survival silently.
- The loot prompt returns straight after an interrogation. The lead route starts when the map opens (no hover needed).

## Build 10 (2026-12-05, PR #9): fear, jack-in gamble, heat pace

- **Fear and intimidation**: a panel on a downed ganger with a fear meter and a word (HOLDING OUT / WAVERING / BREAKING /
  WON'T TALK). Aiming, shots, hits and chrome raise fear; each person has their own random, capped profile and some never talk.
  A captive who breaks can also give eddies, a stash or the guard count at a hideout.
- **Jack-in is a gamble**: a burnout (Synapse Burnout animation) gives no intel and need not kill; survivors adapt to it.
- Street groups are hostile but unaware, so the game's own awareness indicator decides when they notice V.
- Heat builds at half speed and cools at half speed.
- Loot prompt waits for the fear interaction. Lead pin reads "Lead: name" and tracks for GPS when selected on the map.

## Build 9 (2026-12-05, PR #8): heat decides who is about

- Street groups with named members up to the heat colour; questioning reveals only the next rank up; anyone revealed can
  always be tracked. Street groups stand in circles or knots facing each other, with varied gangers.
- Vendor talk subtitle moved under the choices with the speaker's own name. Tracked leads always get a pin.
- Leads never hide out on top of V; CONTACTS gives distance and direction. Jack-in stays available after a refusal.

## Build 8 (2026-12-05, PR #7): Phase 2 and 3 in one go

- **Stories**: unconfirmed kills with body checks, hidden survivals (PRESUMED DEAD), comebacks with adaptations and 355
  earned titles, escapes, vacant seats, heirs who start at the bottom.
- **Phase 3 world**: relations and wars, hideout raids and resettling, ties and revenge, betrayal, defection, rumours.
- **Full heat**: contracts, hit squads, bounty hunters, hostages, dearer vendors, and ways to bring heat down.
- **Talking to vendors**: news (100 eddies) and bought leads (750), over 400 non-repeating lines, refusals by local heat.
- Interrogating downed gangers with [F] / [Hold F]; cyan lead pins on the map and minimap; hand over a crew member.
- Leads hole up at hideouts learned from the game's own gangers; notices wait for the menus to close and go in WORLD.

## Build 7 (2026-12-04, PR #6): GANGS and WORLD redesign

- Game-style menu section with GANGS and WORLD pages, faction tabs, fixed card layout on every tab, controller support.
- WORLD feed with filters and clickable standings.

## Build 6 (2026-12-04, PR #5): all gangs and the hierarchy

- 13 factions (Arasaka, Militech and NCPD included), pyramid hierarchy with seat-gated climbing, rank-coloured nameplate frame.
- Off-screen life every six game hours: feuds, arrests, deaths, renown and merit.
- GANGS screen first version, ~125 names per faction, chrome per rank. Corporate hierarchies fixed.

## Build 5 (2026-12-04, PR #4): the Tyger Claws loop

- First nemesis loop: a ganger V beats can survive, rank up, return with new chrome and hunt V.
- Nameplates with name, rank and scars; centred health bar; hunters set up once.

## Builds 2 to 4 (2026-12-04, PRs #2, #3): first play tests

- Compile fixes found by linting against the game's scripts; redscript pinned to 0.5.32.
- No duplicate on respawn; mod log goes to CET's gamelog.log; dev hotkeys moved off F5 and F9.

## Build 1 (2026-12-04, PR #1): skeleton

- Phase 0: repository skeleton, dev setup and three spikes (spawn, persistence, nameplate).

# Phase 2: the street remembers V

Built 2026-12-04 (22:29 onwards, the owner: "complete phase 2 in full"). Lint-clean against the game's 2.5 scripts;
**not yet compiled or played in the game**. Phase 1 notes, the boss heads and the menu screens are in
[PHASE1.md](PHASE1.md).

## Rules for faction heads (owner, 22:31 to 22:42)

- Always at least a 25% chance to survive a "death", whoever killed them, and the same roll when a feud would kill them.
- Never join V's crew.
- Interrogation gives **only the next rank up**: a plain ganger knows rank 2, rank 2 knows rank 3, and so on. Only a
  rank-4 lieutenant knows the head, and gives them up 4% of the time. Informants never reveal heads.
- **The heat meter** (owner, 22:42 and 22:44). Heat = the higher of the faction's city-wide fear of V and its enmity
  (negative respect), 0..100, in five stages: 1 from 0 "On their radar", 2 from 10 "A problem", 3 from 25 "A threat",
  4 from 45 "Public enemy", 5 from 70 "All-out war". Each stage lets the next rank of the hierarchy out into the
  world (sightings and tracked leads without a grudge) and makes the faction's ordinary, game-spawned gangers tougher
  (+2 levels and +10% health per stage above 1). **It never stops anyone with a grudge hunting V**; only the head also
  needs a lead from a lieutenant and stage 5. Shown as a meter with stage notches in each GANGS faction summary and,
  slimmer, in WORLD's standings. Saves from before Phase 2 are seeded once from their history.
- **Sightings.** Each director tick (10 s) with V on foot, out of combat and nothing else going on, a 0.8% chance
  (about once every 20 minutes) that a ranked, grudge-free member of a faction present in V's district (the game's
  own gang list per district) turns up about 60 m ahead: "Word on the street: ...". Not hostile until V starts it.

## Systems

| System | How it works | Code |
| --- | --- | --- |
| Fear | Each nemesis has fear (0..100) next to hate. Beatings +15, interrogation +20, sparing +5. | `NemesisRecord.fear`, `RNStreetRules` |
| Mercy | A beaten nemesis still alive 25 s later (and not "killed" since) is spared: hate -10, respect +5 in the district. | `Director.WatchForMercy / ConfirmMercy` |
| V's crew | A spared nemesis below rank 4 whose fear beats his hate may defect: `JoinPercent = 15 x spared + (fear - hate) / 2`, max 75%. Up to 6 crew; 2 come to back V up when a hunter arrives (friendly to V, hostile to the hunters). They leave their faction (gang `VCrew`, `formerGang` kept for names); their seat fills down the ladder. A crew member killed is gone. | `Director.JoinCrew / SpawnCrew / ArmCrew` |
| Interrogation | Grab a ganger (the game's grab) and hold 3 s. Talk chance `75 + fear here / 4 - 12 x rank` (15..100). Gives one unexposed member of the next rank up. | `Hooks/GrabHook.reds`, `Director.Interrogate` |
| Leads | An exposed member shows in CONTACTS and in their dossier. Track one (one at a time): when V is on foot and out of combat, he waits about 60 m ahead with his backup, pinned on the map (bounty pin), not hostile until V starts it. Walk 350 m away and he goes to ground for a game hour. | `Director.Track / StartTarget` |
| District standing | Per faction per district, and city-wide: fear 0..100, respect -100..100. Labels Known, Respected, Feared, Enemy. Beating: fear +4, respect -2; killing: fear +6, respect -5; sparing: respect +5; interrogating: fear +3; tribute: respect +15 everywhere. | `RNStreetSystem.Shift` |
| Hesitation | A due hunter may put it off 2 h while V is somewhere the faction fears V (`fear / 2 - 5 x rank`, max 60%), or, for ranks 1 to 2, where they respect V (50%). Enemies never hesitate. | `Director.Hesitates` |
| People V knows | Every vendor whose shop V opens. Like +6 the first visit and once per game day after; fear = half the worst fear of V in their district. At like 30 they become an informant. | `Hooks/VendorHook.reds`, `RNStreetSystem.Visit` |
| Informants | Before a hunt, 60% chance an informant texts a warning and the hunter comes about 15 game minutes later. Each world tick (6 h), 35% chance per informant (at most once a game day) of a lead on rank 2 to 4 of the faction that hates V most. | `Director.Hesitates / InformantTips` |
| Diplomacy | CONTACTS > DEALS. Tribute to a faction: `1000 + 40 x its total hate` eddies, a 24 h truce (no hunts from it), every member's hate -15, respect +15. Pay-off: `500 x rank + 30 x hate` eddies ends one grudge (not while he's hunting V). | `Director.PayTribute / PayOff` |
| Messages | Taunts (40% when a beaten nemesis climbs), defections, warnings, leads, new informants, truces, pay-offs, crew lost. Shown on screen ("Message from ...") and kept (last 30) in CONTACTS. Written fresh, built from templates when shown. | `RNStreetSystem.Send / TextLine` |

## Decisions (Claude, by the owner's rule: weigh, recommend, act, list them here)

1. **Texts are on-screen messages plus a CONTACTS list, not real phone texts.** The game's phone messages come only from
   quest journal entries; scripts can't add new ones safely. Revisit with a phone framework in Phase 4.
2. **A new CONTACTS tab** holds the crew, people, leads, deals and messages, instead of more panels on GANGS or a new
   hub button. LB / RB reach it; the hub keeps two buttons.
3. **Interrogation is the game's own grab, held for 3 seconds.** No new key, no dialogue choice to build; it works
   the same on pad and keyboard.
4. **Sparing is leaving a beaten nemesis alive for 25 seconds.** Cyberpunk has no "spare" button; walking away is the
   natural choice.
5. **Acquaintances are vendors for now** (every shop goes through one screen we can hook). Fixers, ripperdocs and
   bartenders need their own hooks: later.
6. **Diplomacy pays immediately on select**, with the price on the row. No confirmation popup yet.
7. **Standing is per district and city-wide.** District standing drives hesitation; city-wide heat drives the
   stages (owner: "standing threshold with that gang", "fear/enemy").
8. **The city-wide view takes the full change from each fight.** Stage 5 (70) then takes about 12 to 18 fights with
   one faction; at half it would take 30 or more.
11. **Stage thresholds 0 / 10 / 25 / 45 / 70**, widening as they climb, so early stages come quickly and war takes
    commitment.
12. **"Higher level base enemies"** is a stat boost on the game's own gangers (level and health), not swapped
    character records: it touches every ganger of the faction without changing who the game spawns.
13. **Ranked members appear in the world as sightings** near V, in districts where their faction is present, rather
    than as permanent placed NPCs. Cheap, never inside a quest, and cleaned up like hunts.
9. **Mod Settings is not in this phase.** It needs the Mod Settings mod, an extra dependency, and the owner tests on the
   base game plus our frameworks only. Tuning stays in `RNRules` / `RNStreetRules`.
10. **Crew do not follow V around yet.** They appear when a hunter comes. A follower AI command is untested ground; it
    can come once the backup version works in game.

## Not checked in the game yet

- The grab hook (`NPCPuppet.MountingStartDisableComponents`) firing on V's grab, and the 3 s hold.
- The vendor hook, and whether vendor and district names localise (they may show a raw key).
- Map pin type and variant for tracked leads (`Mappins.QuestDynamicMappinDefinition`, `BountyHuntVariant`).
- Crew attitudes: friendly to V and fighting the hunters.
- Select on pad (A) and keyboard for CONTACTS rows.

## Fixes after the first Phase 2 test (22:55)

- **Deals paid by clicking elsewhere.** The game's `select` action is pad A *and* the left mouse button, so any click
  on CONTACTS used the selected row. Now mouse clicks count only on a row itself; `select` from the global handler only
  works after moving with the d-pad / arrow keys. **Every payment asks first**: a CONFIRM PAYMENT box with the price,
  the effect and V's eddies, Cancel selected by default; B / Esc cancels.
- **Hub pop-outs still out of line.** The game opens its pop-out menus at fixed spots and narrowing its buttons did
  not take, so the mod no longer touches the game's button row at all: GANGS and WORLD sit in their own row at the
  bottom centre, between SKIP TIME and DATABASE.

## Fixes after the second Phase 2 test (23:47)

- **Crew member turned up twice.** Two hunts in a row each spawned the crew. The director now remembers which crew
  members are in the world and re-uses one that is still there instead of spawning a copy.
- **Heat meter colours.** The meter is split into five segments, one per stage, each in the colour of the rank that
  stage lets out (grey, green, blue, purple, gold). Reached segments are bright, the rest dim. A thick yellow marker
  (owner, 23:57) shows the exact heat and sticks out above and below the bar.
- **Informants had no action.** Informant rows in CONTACTS are now selectable: buy a lead for 750 eddies (confirm box
  first), once per game day per informant. It gives a rank 2 to 4 member of the faction that hates V most.
- **Interrogation gave no pin.** The lead was refused because the faction's heat stage was too low. Now the lead is
  always tracked; the message says which stage it surfaces at, CONTACTS shows "Surfaces at heat stage N (now M)",
  and the pin appears when they come out.
- **Boss toughness (decision).** Left as is until the owner says which way: heads x4.0 health, rank 4 x2.5, and a head
  on a borrowed boss body a further x1.5. All in `Core/Rules.reds` (`HealthMultiplier`,
  `BossRecordHealthMultiplier`).
- **Esc on GANGS / WORLD / CONTACTS went back to the game (00:02).** The game's menu controller turns every back
  press into "go back", which on the main menu closes the whole menu. `Hooks/InGameMenuBackHook.reds` skips that
  while the mod's screen is open, or for the very press that just closed it, so Esc / B returns to the main menu like
  Inventory or Character. Esc on the main menu itself still closes it.
- **Messages played behind the menu (00:08).** `RNNotify` now checks the game's `UI_System.IsInMenu`; while any menu
  is open messages wait in a queue (up to 8) and play one after another, 5 s each, once V is back in the world.
- **Every message is in the WORLD feed (00:08).** New feed kinds: NEW GRUDGE, V WON, TRACKING, LEAD FOUND,
  SIGHTING, KEPT QUIET, MESSAGE (texts from nemeses, crew and informants), HUNTING V. Hidden survivals stay hidden:
  the old SURVIVED V entry no longer shows; V learns of it when that nemesis comes hunting ("survived V, and came
  hunting"). Dev-key and "not enough eddies" messages are not news and stay out of the feed.

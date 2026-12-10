# Phase 1 onwards: how the systems work, and play tests

Started as the Tyger Claws nemesis loop; the later sections cover all factions, the hierarchy, the gang screen
and off-screen life. Newest at the bottom.

## Slice 1 (2026-12-04): the core loop

| What happens | Result |
| --- | --- |
| V knocks out a Tyger Claw (non-lethal) | After 3 s, if he is still alive (the game also sends "defeated" to gangers on their way to dying), he becomes a named nemesis ("Razorwire" Mori), hate 20, rank 1. On-screen: "Tyger Claws: Razorwire will remember you." |
| V kills a Tyger Claw | 10% chance he lived anyway: a nemesis with a scar, hate 35, no message (the surprise is when he turns up). |
| His return time comes (2 to 12 game hours, sooner the more he hates V) and V is on foot and out of combat | He spawns about 30 m behind V on the navmesh, with rank minus 1 backup (0 to 4), hostile and already aware of V. Health x1.35 and +3 levels per rank above 1. |
| V beats him again | Rank +1 (Street Soldier, Enforcer, Lieutenant, Captain, Blade of the Clan), hate +20, he returns later. |
| V kills him | Cheat-death roll: 10% + 8% per rank − 12% per scar (3% to 50%). Pass: scar, rank +1, hate +35. Fail: dead for good. |
| V gets 250 m away during a hunt | Hunt called off; he tries again 2 game hours later. |
| Save and reload during a hunt | Spawns don't survive reloads; he's back in the queue for 1 game hour later. |

Code: `Core/Rules.reds` (pure rules, self-tested at startup), `Core/Names.reds` (name tables: append only),
`Nemesis/Director.reds` (the loop), `Hooks/` (game hooks, one per file).

## Not yet (later slices)

Since built: nameplates, the gang screen, new chrome per rank, all factions (see below). Still to come: Mod Settings,
ambush set-pieces, territory rules (hunts only in a faction's districts), phone messages.

## Play test 1 (2026-12-04)

Pass: knockout made a nemesis, F11 hunt spawned him behind V, beaten -> Enforcer with 1 backup, killed -> dead.
A plain Claw killed by V cheated death (roll 0 < 10): "Kickstand", a katana Claw, now waiting to return.
Fixed after: two "will remember you" messages followed by "is dead" seconds later (lethal kills also send
"defeated"); now confirmed after 3 s. Family names no longer repeat among living nemeses.

## Play test 2 (2026-12-04)

Pass. Kills with a gun gave no "will remember you"; knockouts gave it 3 s later. F11 hunt, beaten -> Enforcer worked
again. (The save loaded was from before Kickstand, so he wasn't in it.) Hunt called off at 250 m: not tested yet.

## Slice 2: nameplates (2026-12-04)

Looking at a nemesis shows `"NICK" FAMILY | RANK | scarred xN` on his nameplate (`Hooks/NameplateHook.reds`).

## Slice 3: new chrome per rank (2026-12-04, the owner's pick)

On promotion a nemesis moves to a tougher Tyger Claws record for his rank, same body type (`RNRules.ChromeForRank`):
rank 2 gangster2/biker2 (Sidewinder, Copperhead, Shingen), rank 3 gangster3 / katana martial / tactician shotgun,
rank 4 kunoichi or Zhuo elite, rank 5 kunoichi, Zhuo elite or the ozeki (kanabo heavy). His name stays; his look is
re-picked once and then kept. Records missing in the game are skipped (logged). Flat buffs were cut to +15% health and
+1 level per rank, since the records carry the difficulty now. Nemeses promoted before this catch up at their next hunt.
Dev keys: ] sends the next nemesis now, F6 promotes the angriest waiting nemesis one rank.

## Play test 3 (2026-12-04)

Chrome: pass. Every tier record exists in 2.5 (no "missing" lines); Neon Fang went saratoga -> sidewinder ->
tactician -> kunoichi elite; Glitch cheated death and went shingen -> gangster3 sidewinder.
Fixed after: nameplate name didn't show (Claws' nameplates only show the name after a scan; `NameplateShowHook.reds`
now forces it for nemeses); "hunter attached" ran 27 times in one hunt as he streamed in and out, stacking his stat
buffs (now once per entity); `]` during a hunt now says the next one waits for this hunt to end.

## Names (2026-12-04, the owner: "about 100 per faction, combinations to avoid repetition")

`Core/Names.reds` has lists for 13 factions (Tyger Claws, Maelstrom, Valentinos, 6th Street, Animals, Voodoo Boys,
Scavengers, Mox, Wraiths, Barghest, Arasaka, Militech, NCPD): 25 male and 25 female given names, 25+ family names and
50+ nicknames each, all written for this mod. A name combines them in one of three styles (`Kenji "Razorwire" Mori`,
`"Razorwire" Mori`, `Kenji "Razorwire"`), about 31,000 combinations per faction and body type. A new nemesis never
gets a full name already in the save or a nickname a living nemesis of his faction has, and prefers nicknames nobody
has had. Lists are append-only (saves store indices); the self-test checks a legacy and a new-style name never change.

## All gangs and the pyramid hierarchy (2026-12-04)

- All ten gangs in `RNRules.NemesisFactions()` run the nemesis loop, each with its own titles and chrome tiers.
- Every gang gets a full hierarchy on the first tick of a save: 1 head, 2, 3, 5 seats, plus at least 8 named rank 1
  recruits (19 members). Generated members have hate 0 and never hunt V until V crosses them.
- Pyramid rule (owner): nobody climbs a rank unless a seat above is empty. Surviving V only earns a step up if there is
  room. When a ranked member dies, the member of the rank below who hates V most (then the longest-serving) steps up,
  and so on down the ladder; rank 1 is topped up with a new recruit.
- Seats open off-screen too: once a game day each gang has a 25% chance of losing a ranked member with no grudge
  against V. Stand-in for the Phase 3 simulation.
- Nameplate: the frame around the name is tinted by rank (grey, green, blue, purple, gold). If the nameplate has no
  frame widget, the name text takes the colour. The first nemesis nameplate logs what the frame widget is.
- Dev window (CET): `[` shows/hides the hierarchy, `'` next gang, `;` kills the head of the angriest nemesis's gang.

## Gang screen, corps and police, off-screen life (2026-12-04 evening)

- GANGS button beside Journal on the main menu screen (Hooks/HubMenuHook.reds); the button row is scaled to 0.84 so
  six buttons fit. The screen (UI/GangScreen.reds) fades in, uses the menu sounds, Esc goes back to the menu
  (Hooks/HubBackHook.reds), hovering a card shows details on the right, news on the left.
- Arasaka, Militech and NCPD are nemesis factions (13 in all) with their own titles and chrome tiers.
- Off-screen life: every 6 game hours each faction rolls: 20% feud with a rival (RNRules.Rivals; loser killed 40%),
  5% NCPD arrest (gangs only), 3% other death. Wins add renown; merit = hate + 2 x renown decides who steps up.
  Members keep a fate; news events (RNEvent) are saved, the latest 60. Forgotten dead are pruned.
- Replaces the earlier 25%/day off-screen loss.
- Dev key `\`: a world tick now.

## Fixes after play test (2026-12-04, 21:20)

- The menu behind the gang screen still took the mouse (Journal highlighted through it). The screen now lifts itself
  to the top of the menu's widget tree and hides everything else there while open; Esc, CLOSE, or the menu closing
  any other way (Hooks/HubCloseHook.reds) shows it all again.
- Arasaka, Militech and NCPD had empty hierarchies: the chrome generator's faction list still held only the ten
  gangs, so no character record could be picked ("roster: no character record for Arasaka rank 5" in the log).
  genchrome.py now writes every faction in chrome.json, and `tools/lint.sh` fails if a faction in
  `RNRules.NemesisFactions()` has no chrome or no names.
- The gang screen fills every faction's hierarchy as it opens, so the ladder is full even if the screen is opened
  straight after loading (the background pass runs about 10 s after load) or a faction was added since the save.

## GANGS redesign and the WORLD feed (2026-12-04, 22:00, not yet tested in game)

The owner's play test: the gang screen ran off screen (Tyger Claws with fallen, long recruit rows) and looked plain black,
not like the game's menus; the news panel on it didn't work for them and they asked for a WORLD menu item like the RDR2
mod's, with gang filters.

- **One menu section, two pages.** `UI/MenuScreen.reds` is the shell: GANGS / WORLD tabs at the top (red, cyan with an
  underline when selected, like the game's tabs), a row of faction filter tabs, framed panels drawn with the game's
  own nine-slice shapes (`atlas_shapes_sync`, the parts the hub buttons use), and Back [Esc] bottom right. The hub
  gets GANGS and WORLD buttons after Journal (row scaled to 0.76 so seven fit).
- **Why it was too big.** The 21:20 build lifted the screen to the top of the widget tree to hide the menu; that layer
  isn't scaled to the screen, so the 3840x2160 layout drew at 1:1 pixels. The screen now stays in the hub's own
  (scaled) layer and hides the hub's widgets around it instead.
- **Background.** The hub's background widget (`m_bgFluff`, handed over by `Hooks/HubFluffHook.reds`) is kept visible,
  with a lighter shade over it. If it can't be found the screen falls back to a dark backdrop. The log says which.
- **Always fits.** GANGS rows wrap at 8 cards, the fallen row shows the newest 8 (the count says how many), and if
  the pyramid is still taller than its panel it is scaled down to fit. WORLD pages 15 events at a time.
- **WORLD.** Filters: ALL or one faction. V's kills and nemeses cheating death are now events too
  (`RNEventKind.KilledByV` 7, `CheatedDeath` 8).

### Fixed GANGS layout (22:10, the owner: "the scaling is changing between tabs. This should never happen")

The 22:05 build sized each card by its content (one or two lines) and scaled the pyramid to fit, so tabs looked
different. Now every card is the same size (the two-line size the owner liked on Tyger Claws), nothing is scaled, and the
content is capped so the worst case fits at full size: the bottom rank shows at most 2 rows (16, "+N more" beyond),
the fallen 1 row (newest 8). Worst case is about 1300 of the panel's 1600 units.

### Hub pop-out menus out of place (22:11)

Scaling the hub's button row to 0.76 moved the buttons on screen only; the game still opened the pop-out menus
(Backpack / Crafting, Gallery / Shards / Tarot) where the full-size buttons would be. Now the row isn't scaled:
every button in it is narrowed to 3000 / 7 (about 430) units, so the layout and the pop-outs agree.

### Controller support (22:15, the owner: "I want a unified experience")

Read from the game's own hub scripts (decompiled locally with `redscript-cli decompile`, for reference only, not copied):
the hub's input goes through `MenuHubGameController.OnButtonRelease` (global), its hint bar is a `ButtonHints`
(`m_buttonHintsController`, widget `button_hints`), and the game's tab conventions are `prior_menu` / `next_menu`
(LB / RB, keys 1 / 3) for top tabs and `prior_sub_menu` / `next_sub_menu` (LT / RT, keys 8 / 9) for sub tabs.

- The hint bar now stays visible over GANGS and WORLD and shows the screen's own hints (device-correct icons).
- LB / RB switch GANGS / WORLD, LT / RT step factions (WORLD includes ALL), the d-pad / arrow keys move a highlight
  between members (dossier follows) or page the feed, B / Esc closes.
- On the hub itself, LT opens GANGS and RT opens WORLD, with hints. Our hub buttons copy Journal's focus setting, and
  the log lists Journal's controllers, in case the pad cursor needs a native navigation controller on them too.

## Boss-fight heads (22:25, the owner: "the nemesis to feel like a boss fight, especially if they are at the top of the ladder";
## 22:26: "only the top characters should have the boss type models/mechanics")

- Health scales by rank: x1.0, x1.25, x1.6, x2.5, x4.0 (`RNRules.HealthMultiplier`). Level bonus unchanged.
- Only the head (rank 5) is a boss. When he hunts V he is tagged `RealNRAGE.Boss`; `Hooks/BossHook.reds` wraps
  `ScriptedPuppet.IsBoss()` so the game's boss rules and boss health bar apply to him. `Hooks/BossBarNameHook.reds`
  puts his title and name on the bar.
- Boss body: `Core/Bosses.reds` lists the game's boss records per faction and body. Each is checked in game (exists,
  and its Affiliation is his gang) and the first fight logs every rejection. The pick is fixed per head (by id) and is
  not saved: his own elite record stays his. A boss body gets x1.5 health (its record is already a boss); a head
  with no boss body keeps his record with x4.0.
- Heads always have a chance to survive (owner 22:31): at least 25% to cheat death, whoever killed them, and the same roll when a feud would kill them.
- Dev key `.`: the next faction's head comes after V now (one faction per press), to try every boss.
- Not yet checked in game: whether quest bosses (Royce, Sasquatch, Oda) behave outside their quests, and which
  outpost minibosses belong to which gang. The log says which records were used or skipped.

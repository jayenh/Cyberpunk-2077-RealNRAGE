# Cyberpunk 2077 RealNRAGE

A nemesis system and living-faction mod for Cyberpunk 2077 (PC). Gang members you hurt, beat or let go remember you:
they survive, climb their gang's hierarchy, come back with new chrome, and hunt V. Every gang, the corps and the NCPD
have a full chain of command that keeps changing while you're not looking.

It is a ground-up rewrite, for Night City, of the design of the owner's RDR2 mod RealNRAGE. **No code or written
content is taken from the RDR2 mod or the mods it was built from** (enRAGE, RealNPCs): only the ideas carry over.
See [docs/PLAN.md](docs/PLAN.md).

> **Early development.** Playable for testing, not released. Use a backed-up save.

## Latest changes

The newest builds, newest first. Every build since the start is in [CHANGELOG.md](CHANGELOG.md).

### Build 22 (2026-12-06): camps on open ground

| Feature | State |
| --- | --- |
| **Lead camps stand on open ground**: the spot is checked for open sky and V's level, searched round the hideout, and the hideout moves there (a friend's test found the camp inside or on top of a building) | Needs testing |

### Build 21 (2026-12-06): headers, sent leads, war presence

| Feature | State |
| --- | --- |
| **Gang header on notices**: hierarchy changes, deaths, escapes, revenge, wars and faction texts start with the gang's name (for example "Tyger Claws:") | Needs testing |
| **Leads sent by a faction**: a faction that thanks you for hurting its enemy now puts the lead in LEADS ("The Valentinos sent you this") with a reward in eddies, paid once when you take the target down | Working: shows in LEADS and the faction paid the reward |
| **War shows on the street**: where a gang at war has a presence, street groups come about 60% more often, war gangs are picked first, and the wait between groups is 40% shorter (data: `rules.yaml`) | Needs testing |
| **CONTACTS in five paged boxes**: crew and people on the left, leads in the middle, deals and messages on the right, each with its own pages | Working |
| **Respec V** in Settings: refunds every attribute point and perk (asks first) | Working |
| **Roads found through the traffic lanes**: the police "nearest road" was empty in normal play, so the driving test and parked cars never ran | Working: F2 and F7 vehicles arrive and the driver gets in |
| **Hunters, clash rivals and gang traffic by vehicle** (Settings > Gang vehicles ON): hunts sometimes arrive by car or bike from a lane you can't see; street clashes (more at war) bring the rivals by vehicle; gang cars drive the roads near you | Working: a hunt arrived by car from out of sight. Clashes by vehicle and gang cars in traffic need testing |
| **Traffic census**: the log lists every vehicle record the game puts in civilian traffic, the first step to keeping gang-specific vehicles away from civilians | Needs testing |
| **Driving test keys moved**: F2 (car) and F7 (bike) instead of End and Insert | Working |

### Build 20 (2026-12-05): Phase 5, data layer plus script

| Feature | State |
| --- | --- |
| **Data layer (TweakXL)**: war bands per gang, hostile rival pairs, police neutral to them, car lists, density and clash numbers, all editable in `r6/tweaks/RealNRAGE/*.yaml` | Working: the war-band records load |
| **War shows on the street**: clashes follow the war state (65% at war, 30% otherwise) and both sides join their war bands so the game's own AI fights | Working: a Maelstrom and Tyger Claws fight was logged; how police react is not checked |
| **Gang cars at the kerb** (Settings > Gang vehicles, off by default, experimental, per-faction lists from data) | Not working until Build 21 (the road lookup was empty); retest |
| **TweakXL is recommended**: without it the mod uses the same numbers built in, but war bands (gangs fighting each other) need it | Needs testing |
| **Not built**: cars driving in to arrive, cars in traffic (need driving AI that cannot be tested without the game) | Future |

### Build 19 (2026-12-05): Phase 4 complete: people, settings, fondness

| Feature | State |
| --- | --- |
| **Opinions fade**: every 6 game hours like and fear drift toward neutral (informants keep theirs); a well-liked person passes goodwill to a neighbour in their district | Needs testing (slow to see) |
| **SETTINGS button** under the row of three on the hub, opening a Settings tab | Working |
| **Event density** (normal / low / high): stretches the gaps between hunts, events and street groups 1x / 2x / 0.6x; saved | Needs testing |
| **Text pop-ups** ON/OFF (texts stay in CONTACTS) | Needs testing |
| **Light fondness**: close vendors (like 70+, 6+ visits) send warm texts, miss V after 5 days and greet V warmly; switch off in Settings; texts and greetings only, 60 new lines | Needs testing |

### Build 18 (2026-12-05): spikes removed

| Feature | State |
| --- | --- |
| **Phase 0 spike code removed** (spawn spike, downed-NPC reports, F2 / F7 dev keys) | Needs testing |
| **Phase 5 TweakXL spike file removed** (the real data files stay; TweakXL is now listed under Requirements) | Needs testing |

### Build 17 (2026-12-05): safe-space fixes

| Feature | State |
| --- | --- |
| **Hunts hold until the game reports V's zone** (it reads "unset" right after a load, which let a hunt start in an apartment) | Needs testing |
| **Hunters give up in a safe place**: 6 seconds in a safe zone (apartment, Lizzie's, the Afterlife) calls an active hunt off | Needs testing |
| **Hunt log shows V's zone** at start (2 = safe) | Working |

### Build 16 (2026-12-05): Phase 4 start, spawn safety, pacing

| Feature | State |
| --- | --- |
| **People remember V**: named characters (Claire and others) keep the game's name; unnamed vendors get generated names; vendors remember being hurt or helped, and word spreads through the district | Needs testing |
| **Opinion sets prices**: friends up to 10% off, wronged up to 15% more; vendors open with a line that fits what they remember (170 non-repeating lines) | Needs testing |
| **Texts and favours**: informants text thanks, friends ask a favour (hurt a faction within 18 hours, 400 eddies); "Text from NAME" notice, wrapped, 5 to 14 s, phone sound | Needs testing |
| **Spawn distances**: street groups 32-55 m, camps 110 m; members snapped onto the navmesh (no floating) | Needs testing |
| **No spawns in safe zones**, for 2 s after a load, or 15-75 s after leaving a safe place | Needs testing |
| **Pacing**: one hunt per 5 minutes, 3 minute gap after any event, calm street groups leave after 8 minutes; the world ticks hourly with the same 6-hour average | Needs testing |
| **Dev key** PgUp (`rn_dev_text`): a test text from a vendor | Working |

### Build 14 (2026-12-05): characters, infighting, queues, vendor names

| Feature | State |
| --- | --- |
| **Hub buttons** no longer touch (placed one by one, centred between SKIP TIME and DATABASE) | Needs testing |
| **Vendors have personal names** in CONTACTS ("Hana Mori, Clothing Vendor") | Needs testing |
| **Characters change**: temper, loyalty and ambition shift with beatings, cheated deaths, infights, feuds and grief | Needs testing |
| **Infighting** inside gangs (off-screen, mostly the lower ranks): the loser drops a rank, someone below steps up, nobody dies; heads are never touched by world events without V | Needs testing |
| **Returning survivors act in character**: hunt at once or take their seat back by temper and loyalty; the ambitious return a rank higher | Needs testing |
| **An emptied gang draws its head out** to hunt V | Needs testing |
| **Handing over a crew member**: 25% killed for good, otherwise back at the bottom rank or queued for a place, with messages | Needs testing |

### Build 13 (2026-12-05): spacing, hunts and street groups, no sure deaths

| Feature | State |
| --- | --- |
| **Hub buttons** GANGS / WORLD / CONTACTS spaced and centred between SKIP TIME and DATABASE; menu content centred | Needs testing |
| **A hunt waits for a street group** the mod spawned, so hunters and a street group don't fight on arrival | Needs testing |
| **Nobody is sure to be dead**: standing over a body rolls survival silently too, with no "is dead" message | Needs testing |

### Build 12 (2026-12-05): spawn spots, CONTACTS button, jack-in odds

| Feature | State |
| --- | --- |
| **Spawn rework**: hunters, street groups and clashes appear on V's level under the same cover, out of sight, with a walkable route to V, never in a building above or below; random direction all round V | Needs testing |
| **CONTACTS button** on the main menu hub beside GANGS and WORLD | Needs testing |
| **Jack-in is harder**: intel 55% minus 8% per rank (min 15%) | Needs testing |
| No "is down, not out" message after a beating; loot stays hidden while the panel still offers a question | Needs testing |

### Build 9 and 8 (2026-12-05): heat decides who is about, stories, vendors

| Feature | State |
| --- | --- |
| **Heat decides who is about**: street groups with named members up to the heat colour; questioning reveals only the next rank up; anyone revealed can always be tracked | Needs testing |
| **Talking to vendors**: news (100 eddies) or a lead on a ranked gang member (750, 600 from an informant); they may refuse when the gangs around them are hot; 400+ lines that don't repeat | Working in game |
| **Interrogating downed gangers**: [F] Interrogate or [Hold F] Jack in, shown as the game's control hints | Working in game |
| **Tracked leads**: cyan "!" marker on the map and minimap, route from the map; CONTACTS gives distance and direction | Working in game |
| **Stories**: unconfirmed kills, hidden survivals (PRESUMED DEAD), comebacks with titles, vacant seats, heirs at the bottom | Working in game |
| **Full heat**: contracts, hit squads, bounty hunters, hostages, dearer vendors, ways to cool down | Working in game, except parts that Need testing |
| Hand over a crew member to the faction they left | Working in game |

## What it does today

- **Nemeses.** Knock out a ganger (or, rarely, kill one who turns out to have lived) and they get a name and a grudge.
  Some game hours later they come hunting V, with backup, tougher each time. At most 8 hunt V at once, and nobody
  hunts V without a reason (V fought them, or revenge, a bounty or a contract).
- **Make sure, or they come back.** Kill a named nemesis with anything but an explosion, a headshot or a lethal
  takedown and V only sees them drop, with no message. Stand over the body (or loot it) once the fight is over to make
  sure; walk away and they may have lived (40% plus 5% per rank, 10% less for each earlier escape, 10% to 65%; heads
  never below 25%). V finds out when they turn up again, with chrome against whatever nearly killed them, maybe an
  earned title (355 of them, never two alike at once: "Kenji Mori, the Scorched"), and a line about where V left them.
- **Escapes.** A named nemesis below a quarter health may cloak and run (calculating ones more often than hot-heads).
- **Vacant seats and heirs.** A dead or presumed-dead member's seat stays VACANT for a while (no instant reshuffles,
  nothing given away). When V's kill is settled, the ladder moves up and their kin joins at the bottom as heir,
  already toughened against whatever killed them, and comes for V.
- **Stories.** Each member's GANGS dossier keeps a HISTORY WITH V: how and where every fight went. A survival stays
  secret (the card says PRESUMED DEAD) until they come back. WORLD > FALLEN lists V's dead enemies and their stories.
- **13 factions.** Tyger Claws, Maelstrom, Valentinos, 6th Street, Animals, Voodoo Boys, Scavengers, Mox, Wraiths,
  Barghest, Arasaka, Militech and NCPD, each with its own rank titles, names and chrome.
- **A pyramid hierarchy for every faction**, created when a save first loads: 1 head, 2, 3 and 5 ranked seats, and at least
  8 named recruits. Nobody climbs a rank without an empty seat above. When a member dies, the best member of the rank
  below steps up, and so on down the ladder.
- **New chrome per rank.** A nemesis who climbs swaps to a tougher character record for the new rank.
- **Heads are boss fights.** Health climbs with rank (x1.25 at rank 2 up to x2.5 at rank 4). A faction's head
  fights as a boss: the game's boss health bar with their own title and name, boss rules, and, where the game has
  one for their gang and body, a borrowed boss body (Royce's exoskeleton for the Maelstrom, Sasquatch for the Animals).
  Heads always have at least a 25% chance to survive, never switch sides, and stay out of sight until V has earned
  them: a lead from one of their own lieutenants, and a faction that fears V or calls V an enemy.
- **A heat meter per faction**, in five stages that match the rank colours (grey, green, blue, purple, gold). Now and
  then a few of a local faction's gangers hang out on the street with one or two named members, never above the heat
  colour (at green heat: greens, maybe a grey). They are the game's own street gangers and only fight if V starts it.
  The heat also toughens the faction's ordinary gangers. Anyone with a grudge hunts V whatever the heat.
- **Interrogation.** Grab a ganger and hold them for a few seconds, or look at one who is knocked out and press
  **F** (they may refuse) or hold **F** to jack in (a gamble: intel 55% minus 8% per rank, at least 15%, and the burn-out can
  kill them or leave them back with a new scar). They can only give up the
  next rank up, and only once the faction's heat has reached their own colour: a grey at grey heat can name a green,
  but a green questioned before green heat knows nobody V can use. Only a purple knows the head, and almost never tells.
  Beating or killing someone V has a lead on raises their faction's heat a lot; that is how V climbs the colours.
- **Hideouts and leads.** Every faction has hideouts, learned from where the game itself puts its gangers. A lead
  holes up at one of them. Track a lead in CONTACTS and their hideout gets a cyan "!" marker on the map and minimap
  (select it on the map and Track Waypoint for a route); go there and they are waiting with their people, not
  expecting V. Anyone revealed can be tracked straight away, whatever the heat. Beat the one who holds a hideout there and V has cleared it.
- **Mercy and V's crew.** Beat a nemesis and leave them alive: one who fears V more than they hate V may text V and
  switch sides. Crew members come to back V up when a hunter arrives. V can also hand one back to the faction they
  left (CONTACTS): their old faction cools off, and they live on at the bottom rank, hating V.
- **Standing.** Each faction rates V per district (Known, Respected, Feared, Enemy) from what V does there. A faction
  that fears V sometimes loses its nerve; one that respects V calls off its small fry.
- **People V knows.** Vendors remember V. Keep trading with one and they become an informant: a warning before a
  hunter comes, and now and then a lead.
- **Talking to vendors.** A vendor's own choice list gets two more: **Ask about the news** (100 eddies) and **Buy
  information** (a lead on a ranked gang member, 750 eddies, 600 from an informant, once a day each), picked like
  Trade. A vendor who talks through a scene (like Claire at the Afterlife) shows **[R]** news / **[Hold R]**
  information in the control hints on the right instead.
  V's question and their answer show as a subtitle line, from over 400 lines that don't repeat. The more heat the gangs
  around them have, the likelier they won't talk; a vendor who likes V, or is V's informant, talks more easily.
  Nothing new to tell, or nothing V can afford, costs nothing.
- **Diplomacy.** A sit-down with a faction through a fixer (a day's truce, cooler grudges, and the heat down a stage), or
  pay one nemesis to drop their grudge.
- **Full heat.** At 90 a faction puts a contract on V: hit squads with netrunners (ninjas for Arasaka, MaxTac for NCPD),
  their turf attacks on sight, the people V knows there sell V out, vendors there charge more, other factions send
  bounty hunters, and they may jump one of V's crew and hold them until morning (rescue them or pay). It lifts below
  70. Ways down: lay low, a sit-down, work for their enemies at war, give them a lead on a rival, or send a defector
  home.
- **Messages.** Nemeses taunt, defectors check in, informants warn: on screen as they arrive (held back while a menu
  is open, then shown once V is back in the world), kept in CONTACTS, and in the WORLD feed.
- **Nameplates.** Looking at a nemesis shows their name, title and scars, in a frame coloured by rank (grey, green,
  blue, purple, gold).

  ![Nameplate with the gold frame of a gang head](docs/images/nameplate-rank-frame.jpg)
- **GANGS, WORLD and CONTACTS in the game's menu.** Three buttons (GANGS, WORLD, CONTACTS) at the bottom of the main menu screen, between SKIP
  TIME and DATABASE, open the mod's own menu section, with GANGS / WORLD / CONTACTS tabs along the top like the game's other menus.
  - **GANGS** shows each faction's pyramid, every member as a card framed in their rank colour, a dossier on the member
    under the mouse, and the latest fallen and how they went. It always fits on screen at the same size on every tab:
    cards are one fixed size, long rows wrap, and very long ranks show a count of the rest.
  - **WORLD** is the feed of everything that happened (feuds, wars, hideouts changing hands, betrayals, arrests,
    deaths, step-ups, V's own fights, every on-screen message), newest first, a page at a time, filtered by faction.
    A standings list shows every faction's members, open seats, how many are after V, its heat and whether it is at
    war; click one to filter the feed.
  - **CONTACTS** is five boxes, each with its own pages (PREV / NEXT): crew and people V knows on the left, leads in the
    middle, deals (tribute and pay-offs, priced in eddies) and messages on the right. **SETTINGS** is a button under the row of three.

  ![The GANGS screen: the Tyger Claws pyramid, head at the top, with the dossier on the right](docs/images/gang-screen-tyger-claws.jpg)
- **Off-screen life.** Every 6 game hours factions feud with their rivals, gang members get arrested by NCPD, and
  members die. Standing won in feuds, together with hatred for V, decides who steps up into an empty seat.
- **A city that moves without V (Phase 3).** Factions sour on each other with every fight until war breaks out;
  factions at war fight more and raid each other's hideouts, which change hands. Members have a temper, loyalty and
  ambition, and ties to each other (kin, friends, rivals): kill someone's kin and they swear revenge, on V or on the
  faction that did it. Ambitious, disloyal members betray the one above them or go over to the enemy. Word of what V
  does gets around the other factions on the same streets. GANGS shows each faction's wars and hideouts, and each
  member's character, ties and what they remember.
- **People remember V.** Vendors and other people V deals with keep the game's own name for named characters and get a
  generated name otherwise. They remember being hurt or helped, word spreads through their district, and it fades over
  days. Friends give up to 10% off and the wronged charge up to 15% more, and vendors open with a line that fits what
  they remember (170 lines that don't repeat). Close vendors send warm texts, miss V after a few days away, and greet V
  warmly (switch off in Settings).
- **Texts and favours.** Informants text thanks, friends ask a favour (hurt a faction within 18 hours for 400 eddies).
  Texts arrive as "Text from NAME" with a phone sound, stay in CONTACTS, and can be turned off as pop-ups.
- **Gang headers and leads sent by factions.** Every notice about a gang (step-ups, deaths, escapes, wars, revenge, texts)
  starts with the gang's name. Any faction may thank V for hurting an enemy with a lead of its own in LEADS ("The
  Valentinos sent you this") and pays eddies once V takes the target down.
- **War is visible on the street.** Gangs at war get more street presence in their districts (about 60% more groups, war
  gangs picked first) and both sides fight each other: the game's own AI, driven by war bands from the data files.
- **Street groups and spawns.** Hunters, street groups and clash rivals appear out of sight, at a random direction round
  V on V's own level with a walkable route, never in a safe place and never straight after a load or leaving one.
  Street groups stand in a circle or two knots facing in and watch V when V comes near; they only turn hostile if V
  provokes them. A hunt waits while a street group is about.
- **Vehicles (Settings > Gang vehicles).** With it ON, hunts and some street clashes arrive by car or bike from a lane
  V can't see, war clashes use vehicles more, gang cars drive the roads near V, and gang cars park near street groups.
- **Settings.** Event density (normal / low / high), Fondness, Text pop-ups, Gang vehicles, and **Respec V** (refunds
  every attribute point and perk, asks first). Saved with the game.
- **Characters change.** Temper, loyalty and ambition shift with beatings, escapes, infights, feuds and grief. Inside a
  gang the lower ranks infight (the loser drops a rank, nobody dies; heads are never touched without V), returning
  survivors act in character, and an emptied gang draws out its head.
- Everything is saved **inside the game save**, so loading an older save rolls the world back with it.

## Requirements

Cyberpunk 2077 **2.5** on PC (Steam, GOG or Epic), with these frameworks:

| Framework | Version tested | Why |
| --- | --- | --- |
| [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) | 1.31.1 | Loads native plugins |
| [redscript](https://github.com/jac3km4/redscript/releases/tag/v0.5.32) | **0.5.32**. Not 1.0.x yet: 1.0.4 rejects Codeware 1.21.6 at launch | The language the mod is written in |
| [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) | 1.21.6 | Spawning, game callbacks, UI |
| [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197) | 1.12.2 | Loads the mod's data files (`r6/tweaks/RealNRAGE/*.yaml`): war bands, gang car lists and tuning numbers. Without it the mod runs on built-in numbers, but gangs at war will not fight each other |
| [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) | 1.38.1 | Optional: only for the developer keys and the mod's log |

## Installation

1. **Back up your saves**: `%USERPROFILE%\Saved Games\CD Projekt Red\Cyberpunk 2077`.
2. **Install the frameworks** above, in that order. Download each one and extract it into the game folder, keeping
   its folders. The game folder is the one that holds `bin\` and `r6\`, usually:
   - Steam: `C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077`
   - GOG: `C:\Program Files (x86)\GOG Galaxy\Games\Cyberpunk 2077`
   - Epic: `C:\Program Files\Epic Games\Cyberpunk2077`
3. **Install the mod.** Easiest: **Code > Download ZIP** on this page, extract it, and double-click **`install.bat`**.
   It asks where your game is (with step-by-step help), checks the requirements, shows a link to the code it is about to install, asks, then installs. Run it again
   any time: if there is a newer version it shows a link to what changed and asks before updating. No Git needed.
   (`install.bat` runs `tools\install.ps1`; `-Uninstall` removes the mod.) Or choose one of these:
   - **By hand:** download this repository (Code > Download ZIP), open its `mod\` folder, and copy everything inside
     it into the game folder, merging folders. The scripts end up in `<game>\r6\scripts\RealNRAGE\`.
   - **With the script** (needs Git and PowerShell):
     ```powershell
     git clone https://github.com/jayenh/Cyberpunk-2077-RealNRAGE.git
     cd Cyberpunk-2077-RealNRAGE
     .\tools\deploy.ps1 -GameDir "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
     ```
     Add `-NoDev` to leave out the developer keys, and `-Launch` to start the game afterwards. Close the game first.
4. **Start the game and load a save.** The scripts compile at launch. Every faction's full hierarchy is generated
   the first time a save loads (a few seconds in), or as soon as you open **GANGS**, whichever comes first. Factions
   added by a later version of the mod are filled in the same way on existing saves.

### Check it worked

- No redscript error window at start-up. If one appears, the full message is in `<game>\r6\logs\redscript_rCURRENT.log`.
- The menu shows **GANGS** and **WORLD** buttons at the bottom, between SKIP TIME and DATABASE.
- With CET installed, `<game>\bin\x64\plugins\cyber_engine_tweaks\gamelog.log` has `[RealNRAGE] rules self-test: all passed`.
  The log is written when the game closes.

### Updating and uninstalling

- **Update:** run `install.bat` again (it asks first), or close the game and copy the new `mod\` contents over the old ones (or run `deploy.ps1` again).
- **Uninstall:** run `tools\install.ps1 -Uninstall`, or delete `<game>\r6\scripts\RealNRAGE\`, `<game>\r6\tweaks\RealNRAGE\` and, if present,
  `<game>\bin\x64\plugins\cyber_engine_tweaks\mods\RealNRAGE-dev\`. Saves made with the mod are expected to
  load without it (the mod's saved data is left unused), but this hasn't been tested yet: keep your backup.

## Playing

You play the game as normal. The mod reacts to what you do to gangers; there are no quests and nothing tells you where to go.

**The loop**
1. Knock a ganger out or kill one. After about 3 seconds: "*Gang*: *Nick* will remember you." That person now has a name and a grudge.
2. Later (game hours, when you are on foot, out of combat and not in a safe place like an apartment, Lizzie's or the Afterlife) they come for you with
   backup, from out of sight. Moving 250 m away calls the hunt off for 2 game hours. With Gang vehicles ON they sometimes
   arrive by car or bike.
3. Beat them again and they may climb a rank if a seat above is empty. Stand over a kill for a moment (or loot it) to make sure: some
   survive, and V only finds out when they return, with new chrome and maybe a title.
4. Leave a beaten nemesis alive for about 25 seconds and it counts as sparing them: one who fears V more than they hate V may switch sides
   and join your crew.

**Getting information**
- Grab a ganger (the game's grab) and hold them about 3 seconds to question them. Or knock them out and look at them close:
  **F** questions them (they may refuse), **hold F** jacks in (a gamble; a burn-out may kill them).
- At a vendor, pick **Ask about the news** (100 eddies) or **Buy information** (a lead, 750 eddies, 600 from an informant,
  once a day each) from their choices, or **R** / **hold R** where the control hints show them. The more heat the gangs
  around them have, the likelier they won't talk.
- Leads appear in CONTACTS. Track one and a cyan "!" appears on the map; select it and Track Waypoint for a route. Go there and the
  person is waiting with their people. Factions may also send you leads themselves, with a reward.

**Heat and the street**
- Each faction has a heat meter (grey, green, blue, purple, gold). Hurting people V has a lead on raises it a lot; it decides
  which ranks are about, how tough their ordinary gangers are, and who can be questioned. At 90 the faction puts a contract on V.
- Cool a faction down by laying low, a sit-down through a fixer, working against their enemies, giving them a lead on a rival, or
  sending a defector home.
- Wars are visible: gangs at war turn up more often in their districts, and you may see them fight each other.

**Menus**
- Open **GANGS**, **WORLD**, **CONTACTS** or **SETTINGS** from the main menu screen (on a pad: **LT** / **RT**).
  Inside, the game's own keys work, with hints at the bottom right for keyboard or pad:

  | Does | Pad | Keyboard / mouse |
  | --- | --- | --- |
  | Switch GANGS / WORLD / CONTACTS | LB / RB | 1 / 3, or click the tab |
  | Previous / next faction | LT / RT | 8 / 9, or click the tab |
  | Move between members (GANGS), pages (WORLD), rows (CONTACTS) | D-pad | Arrow keys, or point |
  | Previous / next box (CONTACTS) | | Arrow keys on the highlighted box, or click PREV / NEXT |
  | Track a lead, pay a deal (CONTACTS; payments ask to confirm) | A | Click the row |
  | Back to the menu | B | Esc or right click |

## Developer keys (Cyber Engine Tweaks)

Bound in the CET overlay under Bindings > RealNRAGE-dev. Chosen to avoid the game's own keys (F1, F3, F4, F5 quick save,
F9 quick load), Steam's F11 and F12, and the navigation keys missing from compact keyboards.

| Key | Does |
| `]` | Send the angriest waiting nemesis after V now |
| F6 | The angriest waiting nemesis climbs a rank, if a seat above is empty |
| `;` | The head of the angriest nemesis's faction dies (opens seats down the ladder) |
| `.` | Boss test: the head of the next faction (one faction per press) comes after V now |
| `,` | Every vendor V knows becomes an informant on V's next visit |
| `/` | The angriest waiting nemesis below rank 4 joins V's crew |
| `=` | The faction that hates V most fears V 10 more (heat meter) |
| `\` | The streets move on: one round of off-screen life now (feuds, arrests, deaths, wars, raids, betrayals) |
| `-` | The faction that hates V most goes to war with its main rival, then the streets move on once |
| PgUp | A text from a vendor V knows, longest wording (`rn_dev_text`; visit a vendor first) |
| F2 | A gang car with riders drives to V; read the log for `drive test:` (`rn_dev_drive`)  |
| F7 | The same with a gang bike (`rn_dev_drive_bike`) |
| Del | A street group of a local faction turns up near V now (`rn_dev_street`) |
| Pause | The next nemesis left for dead survives, and the next one who can run gets away (`rn_dev_lucky`) |
| F8 | Write every record to the log |
| F10 | Delete every record in this save (hierarchies are regenerated) |
| `[` / `'` | Old developer hierarchy window / next faction in it |

## Status

| Phase | What | State |
| 0 | Repo, dev setup, early experiments (spawn, save, downed NPCs; code since removed) | Done |
| 1 | The nemesis loop, nameplates, chrome per rank, names | Done (Tyger Claws first, now all factions) |
| 2 | Every faction and its hierarchy, boss heads, interrogation and leads, informants, mercy and V's crew, people V knows, district standing, diplomacy, messages; GANGS, WORLD and CONTACTS screens | Tested in game |
| 3 | A city that moves without V: wars, hideouts and turf, ties and revenge, betrayal, minds, rumours, news; full heat; stories; downed interrogation; talking to vendors; heat decides who is about | Mostly working in game; long-save performance check still to do |
| 4 | NPC consistency (named-role NPCs keep an identity, remember V, hold opinions, talk and spread rumours; romance is one part), then polish and the Nexus release. Local AI and voice are out of scope | Built; people, texts and settings working, rest needs testing; Nexus release polish still to do |
| 5 | Data layer (TweakXL files for wars, car lists and tuning) plus vehicles: hunts, clashes and gang traffic by car or bike; civilian traffic clean-up still to do | Hunts by car working, rest needs testing |

Design notes and play test results: [docs/PHASE1.md](docs/PHASE1.md), [docs/PHASE2.md](docs/PHASE2.md), [docs/PHASE3.md](docs/PHASE3.md). Dev PC setup: [docs/SETUP.md](docs/SETUP.md).

## Layout

```
CHANGELOG.md        every build since the start, newest first
mod/                 mirrors the game folder; copied into the game as-is
  r6/scripts/RealNRAGE/Core/      saved records and their stories, rules (self-tested), names, titles, vendor talk lines,
                                  chrome tables, boss records, the street (standing, people, texts), turf (hideouts, relations, wars)
  r6/scripts/RealNRAGE/Nemesis/   the director (hunts, the hierarchy, hideout camps), WorldSim (Phase 3 off-screen world),
                                  Downed (questioning downed gangers) and Talk (talking to vendors)
  r6/scripts/RealNRAGE/Hooks/     game hooks, one per file (map pin colour, vendor choices, hub buttons, nameplates...)
  r6/scripts/RealNRAGE/UI/        the GANGS, WORLD and CONTACTS menu screens (MenuScreen, GangPage, WorldPage,
                                  ContactsPage, Widgets, Story: history lines)
  bin/x64/plugins/cyber_engine_tweaks/mods/RealNRAGE-dev/   developer keys (CET), not for players
docs/
  images/            screenshots used in this README
  PLAN.md            the plan, summarised, with a link to the full plan doc
  PHASE1.md          how the systems work, and play test results
  PHASE2.md          Phase 2: interrogation, crew, standing, informants, diplomacy, and the decisions behind them
  PHASE3.md          Phase 3: hideouts, wars, ties, betrayal, minds, rumours, budgets, and the decisions behind them
  SETUP.md           setting up a dev PC from nothing
  spikes/PHASE0.md   Phase 0 experiments and results (history; the code is gone)
  decisions/         decisions and why
tools/deploy.ps1     copy mod/ into the game, optionally launching it
tools/lint.sh        type-check mod/ against the game's compiled scripts, no game needed; also checks every
                     faction has chrome records and names
tools/gen/           generators for Core/Names.reds, Core/Chrome.reds, Core/Epithets.reds (earned titles) and
                     Core/Dialogue.reds (vendor talk lines)
```

## Licence and credits

MIT, see [LICENSE](LICENSE). Built on [RED4ext](https://github.com/WopsS/RED4ext),
[redscript](https://github.com/jac3km4/redscript), [Codeware](https://github.com/psiberx/cp2077-codeware) and
[Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks). Cyberpunk 2077 belongs to CD PROJEKT RED.
This is a fan project, not affiliated with or endorsed by them.

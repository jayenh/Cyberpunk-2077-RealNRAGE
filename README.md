# Cyberpunk 2077 RealNRAGE

> [!WARNING]
> **Game version 2.50 only. Do not update to 2.51 yet.** RealNRAGE is currently tested only on Cyberpunk 2077
> **2.50**. Its frameworks (RED4ext, Codeware, ArchiveXL and TweakXL) have no 2.51 release yet, so the mod cannot load
> on 2.51. Please stay on 2.50 until further notice: this notice will be updated once the frameworks support 2.51.

A nemesis system and living-faction mod for Cyberpunk 2077 (PC). Gang members you hurt, beat or let go remember you:
they survive, climb their gang's hierarchy, come back with new chrome, and hunt V. Thirteen factions (ten gangs plus
Arasaka, Militech and the NCPD) each have a full chain of command that keeps changing while you're not looking, and
the people V deals with remember what V did.

It is a ground-up rewrite, for Night City, of the design of the owner's RDR2 mod RealNRAGE. **No code or written
content is taken from the RDR2 mod or the mods it was built from** (enRAGE, RealNPCs): only the ideas carry over.
See [docs/PLAN.md](docs/PLAN.md).

> [!IMPORTANT]
> **Requirements:** Cyberpunk 2077 **2.50** on PC (not 2.51 yet), plus **RED4ext**, **redscript 0.5.32** (not 1.0.x), **Codeware**,
> **TweakXL** (strongly recommended: without it gangs at war won't fight and the mod's own records are missing) and **ArchiveXL**.
> Cyber Engine Tweaks is optional. See
> **[Requirements](#requirements)** for the tested versions and download links before you install.

> **Early development: expect rough edges.** RealNRAGE is playable for testing, but it is a work in progress and not
> yet released. Systems may not always behave the way they are described, some features are untested in the full game
> (the tables below say which), and bugs, odd spawns and the occasional crash are to be expected. Please back up your
> saves before you play. If something goes wrong, open an issue and attach the two log files named under
> [Reporting a problem](#reporting-a-problem). Reports from other players make this better.

**Contents:** [Requirements](#requirements) · [Latest changes](#latest-changes) · [Features](#features) ·
[Installation](#installation) · [Playing](#playing) · [Settings](#settings) · [Developer keys](#developer-keys-cyber-engine-tweaks) ·
[Status](#status) · [Layout](#layout)

## Latest changes

The last five builds on GitHub, newest first. **State**: **Working** means seen working in a play test; **Needs testing** means built and checked by the compiler but not yet confirmed in game; **Replaced in Build N** means changed later. Every earlier build is in **[CHANGELOG.md](CHANGELOG.md)**.

### Build 35 (2026-12-09): the heads come in person

| Feature | State |
| --- | --- |
| **Own gang bosses for every faction, male and female**: 13 boss identities (title, fighting style, abilities), each built from the gang's own fighters at Boss rarity, so no head is a copy of Royce, Sasquatch, Oda, Kurt or MaxTac any more. A boss has 10x health and three phases: at 66% and 33% he takes no damage for 3 seconds, then uses his move (backup from out of sight, a crew shield of up to 25 s, enrage, or one heal). Fights are meant to last 90 s at least (`Boss.*` in `rules.yaml`) | Working (runner test 2026-12-09: a male and a female boss of each gang tried spawn as their own records; the fight itself needs testing) |
| **Boss hunt**: once a gang's heat is 90%+ and every rank under the head is worn down (purple 1 of 2 missing, blue 2 of 3, green 3 of 5, grey 4 of 8), the head comes for V in person, ahead of the gang's queue, with a fair warning, squad and maybe a car. A boss rides only if his body fits a seat, always as a passenger; big bodies come on foot | Working (runner test 2026-12-09; the boss's arrival in play still needs testing) |
| **Boss cooldown of 48 game hours** per gang after a boss hunt starts (`Boss.CooldownGameHours`), kept apart from the 12 game hours an empty seat takes to refill; killing the head does not reset it | Working (runner test 2026-12-09: still blocked at 12 h with seats refilled, free at 48 h) |
| **Leads on the head**: at gold heat (70%+) a questioned or jacked purple gives up the head half the time, a blue a quarter of the time; the GANGS dossier says so | Working (runner test 2026-12-09: purple 92 of 200, blue 57 of 200, never below gold or from greens) |
| **Personal texts from gang members**: a survivor who takes their seat back texts V "I'm back" in their own words (replacing the "X is alive, and back" notice); a fair warning before a hunt is "I'm coming"; one who returns and hunts at once sends a single "I'm back and coming" text. Each gang has 7 personalities from temper, loyalty and ambition, with 12 lines per personality and text type: 3,276 lines, none repeating the last 6 of its kind | Working (runner test 2026-12-09: right gang and personality, no repeats; how the texts look on screen still needs testing) |
| **No die, come back hunting, die loops**: a member who came back and hunted at once comes back quietly the next time; a presumed-dead survivor who chose their seat is never picked to hunt | Working (runner test 2026-12-09; whether it survives a save and reload still needs testing) |
| **Fair warning only when the hunt can start**, one per hunt; if something still holds the hunt (a quest, a safe place, a car) it waits without a second text, and after 10 real minutes the warning quietly lapses (`Hunts.FairWarningHoldMinutes`) | Working (runner test 2026-12-09) |
| **Hunters on foot appear 60 to 90 m from V and out of sight**, every member (backup, squad mate and specialists too, who hang back away from V); with no such spot the hunt waits and tries again, never closer. The log's `hunt spawn:` line gives each member's distance | Working (runner test 2026-12-09: every hunt 65 to 111 m out, out of sight or behind V) |
| **Cars never take more riders than seats**: up to three cars per hunt, and anyone left walks in from the lane out of sight | Working (runner test 2026-12-09: a squad of 7 in three 2-seat cars, the seventh walked in unseen) |
| **Hostage rescue comes when V arrives**: the captor, their people and V's crew member kneeling with them are placed at street level as V nears the pin, no longer held back by event gaps after a hunt or fight; a tracked lead's camp nearby makes way for it, and tracking the captor as a lead brings the hostage too | Needs testing |
| **The lead pin follows the camp**: the tracked pin moves onto the lead when their camp is placed, so the GPS route carries on, and goes back to the hideout afterwards | Needs testing |
| **Camps and rescues never appear right next to V**: at least 60 m away, behind V or not (`Camp.MinDistance`) | Needs testing |

### Build 34 (2026-12-08): the street after the fight

| Feature | State |
| --- | --- |
| **Gang traffic leaves only when V is 220 m+ away**: from the car and from every rider; the 8-minute timer is gone | Needs testing |
| **Survivors get back in the car after a fight** (8 s out of combat), and the car rejoins traffic; a wrecked car or dead driver sends them off, removed out of sight | Needs testing |
| **Parked street cars sit at the road's edge, along the lane**, never across it or on the pavement; no car at a junction or where there is no pavement | Needs testing |
| **No spawns up a tower**: when V is in an interior area far above the last outdoor spot (a megablock reached by elevator), every spawn path is held like in a safe place: street groups, hunts, camps, traffic, backup, scenes, wakes and NCPD patrols; hunters already out give up after 6 s; hideouts are never learned or used up a tower either (8 m or more above the nearest traffic lane) | Needs testing |
| **Gang-liveried traffic cars are switched to a plain look of the same model**: the game picks a car's look at random from its model's list, so the mod remembers plain looks it sees and swaps a gang look for one of them; a model with none seen yet is left, and the log's "livery check" lines say which | Working (runner test 2026-12-08: 98 plain, 0 gang-looking; the look in play still needs testing) |
| **Cars have a seat for every rider**: hunt, backup and clash cars are picked with enough seats (the data package's seat set); a crew too big for any car comes in two cars (below); the log names the car and its seats | Working (runner test 2026-12-08: no rider is ever left standing) |
| **A lost car releases its riders**: if a gang or civilian car vanishes with riders left, civilians are removed, gang riders walk off the road and go once out of V's sight; the log says whether they were released or went with the car | Working (runner test 2026-12-08) |
| **Vehicles appear at least 80 m from V**: traffic, clash, hunt and patrol cars (rules.yaml `Spawn.CarMinDistanceFromV`), and arrivals pull over to the kerb before the riders get out, so the empty car no longer blocks the lane; hidden road points prefer 80 to 105 m, because cars started 105+ m out stalled in the test | Working (runner test 2026-12-08: every vehicle spawn 80 m+ and out of sight or behind V; how it looks in play still needs testing) |
| **Street-clash cars drive up to the group**: they spawn out of sight (80 m+ from V), drive to the road point nearest the group without leaving the road, pull over, the riders get out and walk to within 8 m of the group and fight (a brawl V sees then runs the NCPD checks) | Needs testing |
| **NCPD sometimes turns up at a brawl V sees**: a small chance (6%), only where neither gang pays NCPD and outside the districts they ignore; a patrol car arrives out of sight about 20 s later. Usually a shootout with the surviving killer, now and then (30%) an arrest: the killer kneels with hands up, then the officers drive off. WORLD feed line PATROL; follows Living City "NCPD and gangs"; the log names which rule kept the cops away | Working (runner test 2026-12-08: patrol 111 m out and unseen, arrest with the kneel; the shootout and the pose in play still need testing) |
| **Crews bigger than a car's seats come in two cars**: the biggest car takes the first riders and a second car of the same model follows 18 m further back on the same road, both 80 m+ out of sight; nobody is left standing in the street | Working (runner test 2026-12-08: 4 riders in 2 + 2, both cars unseen) |
| **Hunt and patrol cars drive to the nearest traffic lane point** to the target (not to V), get their drive command once more if stalled 95 m+ out, and a car standing still 12 s lets its riders out to walk the rest, so no car idles in the road | Working (runner test 2026-12-08: a natural hunt car arrived 12 s after spawn; routes in real streets still need testing) |
| **The NCPD patrol stays until its officers have streamed in** and while its car is still driving up; it waits 4 minutes for the killer | Working (runner test 2026-12-08) |
| **Hunt now skips a gang with a truce** (developer key) | Working (runner test 2026-12-08) |

### Build 33 (2026-12-08): after the test run

| Feature | State |
| --- | --- |
| **Hunt now says why it waits**: the developer key logs which hold it skipped (spacing, calm after a scene, a street group) and which it can't skip, and says in a notice why a member can't hunt | Needs testing |
| **A street group holds a hunt by name**: the log names the group's gang, not the hunter it held back, and the hunt-now target keeps their place in the queue | Needs testing |
| **Fixer heat lines**: the self-test accepts the 3-line heat pools; the stand-in count is stored before it is read (a redscript quirk) | Needs testing |

### Build 32 (2026-12-07): the game's own assets do the work

| Feature | State |
| --- | --- |
| **Gang cars keep their colours**: the mod's gang cars and bikes use their own copies of the gang liveries, so they stay painted while civilian traffic is plain | Needs testing |
| **Survivors bring the right weapon**: one adapted to guns comes with a shotgun, one adapted to blades or blunt hits with a rifle | Needs testing |
| **Boss bodies with the gang's own title**, for every gang, male and female | Replaced in Build 35 (own boss records) |
| **Faces kept on promotion**: a promoted nemesis keeps their face and outfit (every look of a gang shared across its bodies) | Needs testing |
| **Street life**: street gangers smoke, drink, use a phone, squat or lean on a bat, stop to watch V and go back to it; a captive hostage kneels | Needs testing |
| **Giving up**: with Street Cred presence, half the gangers who lose their nerve put their hands up, kneel or cower instead of running | Needs testing |
| **Scenes with props**: police tape and crime-scene lights at a killing, tape at an arrest, bottles and litter where a gang took a hideout; litter at held hideouts near V | Working (runner test 2026-12-08: the props are placed; how they look still needs testing) |
| **Jobs in the journal**: leads, bounties, contracts and hostages are minor quests with a quest pin, completed or failed by what happens; no more pop-ups for them | Working (runner test 2026-12-08: the job and its journal quest; the pin and quest look in game still need testing) |
| **Fixers text the job**: a fixer's bounty arrives in their own phone thread, V replies yes or no, and the fixer confirms the payment there | Working (runner test 2026-12-08) |
| **Every game language** gets the journal and phone lines (English until translated, never bare keys); lines are checked for stray spaces and length | Needs testing |
| **ArchiveXL is now required** (it loads the mod's asset archive) | Working (runner test 2026-12-08: the mod's records load) |
| **Jobs when the target is dealt with elsewhere**: a job stays open while its target is free (it follows them to a new hideout); if you get them another way (another hunt, a street fight, or they join your crew) it completes and pays; if someone else kills them, NCPD arrest them or their own betray them, the job fails and the fixer texts you that someone beat you to it | Needs testing |
| **Camp arrival (play test 20:25)**: a tracked lead or fixer target is placed at their hideout from 150 m when the spot is out of sight or behind you, or still 100 m+ off in view; closer and in view, within 20 seconds at the latest (`Camp.*` in `rules.yaml`, every decision logged). Members stand apart, take idles, and notice you through the game's own awareness. Tracking a lead again while their camp is out keeps the job quest | Needs testing |
| **Fixes after the first test**: a tracked lead's camp now turns up (the lead's own journal quest held it back), only one lead quest at a time, street idles no longer end the moment they start, gang traffic sometimes comes by bike and comes more often, TweakXL reads the chrome and car lists (they were skipped) | Needs testing |
| **Drop leads** in CONTACTS > LEADS: one at a time, or every lead you aren't tracking (asks first) | Needs testing |
| **News from vendors is free**; only information (a lead) costs | Needs testing |
| **Heat in the log**: every change of a gang's heat is a `heat:` line, with the reason and any stage change | Needs testing |
| **From a friend's play test**: killing ordinary gangers adds a little heat (capped per minute); a lead's hideout no longer moves when you track them again, and they turn up even if you tracked them close by; gang traffic only attacks on sight at heat stage 2 or with a contract; a lead pushed out by the 8-lead limit is announced; the log says why no hunt started | Needs testing |
| **Questioning on the 5 key**: on a downed ganger, tap 5 to Interrogate (was Ask) and hold 5 to Jack in, so F is left for looting. Keyboard only for now | Needs testing |
| **Loot straight away**: the loot prompt shows at once on a downed ganger, next to the questioning hints | Needs testing |
| **Fixer offers**: one fixer job at a time; an unanswered offer lapses after 4 game hours; 90 game minutes between offers, 3 a game day at most, and a fixer rests 3 game hours after a job (`Jobs.*` in rules.yaml) | Needs testing |
| **Gang traffic drives like traffic**: gang cars and bikes join the game's own traffic lanes instead of driving their own route; they come more often (a roll every 90 seconds at 60%) and closer (from 40 m, out of sight) | Needs testing |
| **Hitting gang traffic starts a fight**: any hit by V on a gang vehicle or its riders (a blade or a fist included) makes them hostile; so does ramming them twice within 15 seconds | Needs testing |
| **Enemy cooling**: downing a gang's member cools the gangs at war with them by 0.5% (1% for a named member killed) at Normal, at most 1% per gang a minute (`Heat.EnemyCool*`) | Needs testing |
| **Ordinary kills add a little more heat**: the cap is now 1% per gang a minute at Normal (was 0.8%) | Needs testing |
| **Civilian bikes in traffic**: now and then a plain bike with a civilian rider joins the game's own traffic out of sight (at most 3 near V; `Traffic.CivBike*`, `CivBikes: 0` off) | Needs testing |
| **Fixes after play test 22:21**: a tracked story objective far away or with no usable marker ("meet them tomorrow evening") no longer holds back hunts, lead camps, backup and civilian bikes (the log says why in a `story gate:` line); the civilian bikes self-test no longer fails; boss bodies are no longer remade each time they're checked | Needs testing |
| **Fixers text heat changes**: when a gang's heat moves to another stage, up or down (grey, green, blue, purple, gold), the fixer who knows that gang texts V in their own voice: calm at the low stages, alarmed at gold, relieved on the way down (3 lines per fixer per change, 8 for Regina, who also stands in for fixers V hasn't met with her own "not my usual crowd" lines: 256 in all; a fixer never repeats one of their last 3 lines for the same change). One text per gang per game hour at most; a run of kills sends one text for where it ended. `Heat.FixerTexts: 0` turns it off | Working (runner test 2026-12-08) |
| **Laying low cools twice as fast**: leaving a gang alone for 12 game hours now cools it 1% every 6 game hours on their turf and 2% elsewhere at Normal (was 0.5% / 1%); fast 2% / 4%, slow 0.6% / 1.2%. Sleeping and skipping time count (`Heat.LayLowOnTurf` / `LayLowOffTurf`) | Needs testing |
| **Leave a gang alone and its hunts stop**: once V hasn't hurt a gang for 12 game hours (the same wait that starts laying low), it sends no new hunts until V hurts one of theirs again; a hunt already under way plays out. Logged as `hunts: the <gang> have gone quiet` and `V hurt the <gang> again`. `Hunt.QuietAfterLayLow: 0` turns it off | Working (runner test 2026-12-08) |
| **Fighting off a hunt doesn't keep a gang awake**: harm to a hunt the gang sent (the nemesis, backup, escort, contract hit squads, bounty hunters) or to gang traffic that attacked on sight still adds heat, but doesn't restart the 12-hour wait; the log says `(hunt fight, timer kept)`. Camps you track, rescues, street groups, clashes and anything you start still restart it. `Heat.HuntFightsKeepTimer: 0` turns it off | Needs testing |

Test plan: [docs/TEST_PLAN_BUILD32.md](docs/TEST_PLAN_BUILD32.md). Languages: [docs/LOCALIZATION.md](docs/LOCALIZATION.md). Details: [docs/PHASE5.md](docs/PHASE5.md).

### Build 31 (2026-12-07): Living City, the city reacts

| Feature | State |
| --- | --- |
| **News headlines** for big gang events, mentioned by vendors | Needs testing |
| **District reputation**: shops charge more or less by what V did there; one line on WORLD | Needs testing |
| **Street Cred presence and backup radio**: weak gangers flee a famous V, callers radio for backup, a boss texts a warning before a hunt | Needs testing |
| **Turf, night shift, wakes and aftermath scenes**: the district's holder is who V meets, more gang life at night, mourners at a lieutenant's wake, scenes of off-screen killings and raids | Needs testing |
| **Recognition**: harm nobody saw leaves no heat; seen harm does | Needs testing |
| **Adaptive survivors** (speed, range, resistances, a netrunner escort) | Needs testing |
| **Private contracts and debts**: an ambitious lieutenant offers a job on the seat above; unseen kills earn a debtor | Needs testing |
| **Jack-in odds** follow V's Intelligence and cyberdeck | Working (runner test 2026-12-08) |
| **NCPD that picks sides**: raids on gangs that do not pay, and a paid tip-off in CONTACTS | Working (runner test 2026-12-08: a raid and the paid tip-off) |
| **Corp crackdowns** on gangs at war with Arasaka or Militech | Needs testing |
| **Quest-aware spawns**: hunts, lead camps and street groups wait while you are actively on a main or side quest objective; a quest that is only tracked as "go here to start" does not hold anything back | Needs testing |
| **Crew arrive on a call**: in about 6 of 10 hunts a crew member texts "I'm on my way" in their gang's voice, then turns up about 10 seconds later | Needs testing |
| **Escapes always survive**: a cloaked ganger who gets away lives, hardened and adapted to what hurt them | Needs testing |
| **Vendors greet you**: step up to a vendor and they may say something first (what they remember of you, the district's mood or the latest news) | Needs testing |
| **Respec uses the game's own reset**, so perks refund properly and looted cyberware capacity is kept | Needs testing |
| **Fixes**: a fixer lead is never the person you just beat (it paid out at once), interrogation hints wrap, no hunts or prompts while you play Johnny, news no longer reports promotions, settings pages have a page bar | Needs testing |

Details and decisions: [docs/LIVING_CITY.md](docs/LIVING_CITY.md). Every part has a switch in CONTACTS > Settings > Living City switches.

## Features

What the mod does in the newest build. This section is updated with every build, like Latest changes. **Working** means
confirmed in game; **Needs testing** means built but not yet confirmed.

### Nemeses and grudges

| Feature | What it does | State |
| --- | --- | --- |
| Nemeses | Knock out a ganger (or, rarely, kill one who turns out to have lived) and they get a name and a grudge. Some game hours later they hunt V with backup, tougher each time. At most 8 hunt at once, and nobody hunts V without a reason (V fought them, revenge, a bounty or a contract). | Working |
| Hunts | Hunters appear out of sight, from a random direction, on V's level with a walkable route, never in a safe place (apartment, Lizzie's, the Afterlife) and not straight after a load. A hunt waits while a street group is about. After a hunt there is a cooldown (10 game minutes at normal), then the next starts at a random moment within the next 10 real minutes (Settings > Hunt frequency: 5 / 10 / 20). Each gang lets two members hunt at once; the rest queue, and the same member waits an hour of game time before hunting again. Hunters on foot appear 60 to 90 m from V, out of sight, and a car never carries more riders than seats. Moving 250 m away calls a hunt off for 2 game hours. Leave a gang alone for 12 game hours and it sends no new hunts until you hurt one of theirs again. | Needs testing |
| Make sure, or they come back | Anything but an explosion, a headshot or a lethal takedown only looks like a kill. Stand over the body (or loot it) to make sure; walk away and they may have lived (40% plus 5% per rank, 10% less per earlier escape, 10-65%, heads never below 25%). V finds out when they return, with chrome against whatever nearly killed them, maybe an earned title (355 of them) and a line about where V left them. Nobody is certain to be dead. | Working |
| Escapes | A named nemesis below a quarter health may cloak and run. | Working |
| Personal texts | Survivors text V in their own voice when they take their seat back ("I'm back"), before a hunt ("I'm coming"), or both at once: 7 personalities per gang from temper, loyalty and ambition, 3,276 lines in all, never one of the last 6 of its kind. Someone who came back hunting comes back quietly the next time. | Working (runner test 2026-12-09; on screen: Needs testing) |
| Weapons that answer back | A survivor adapted to guns comes back with a shotgun, one adapted to blades or blunt hits with a rifle (the gang's own weapons, from TweakXL copies of its records). | Needs testing |
| New chrome per rank | A nemesis who climbs swaps to a tougher character record, and keeps their face and outfit (every look of a gang is shared across its bodies by ArchiveXL). | Working (faces kept: Needs testing) |
| Nameplates | Looking at a nemesis shows their name, title and scars in a frame coloured by rank (grey, green, blue, purple, gold), with the health bar centred. | Working |
| Vacant seats, heirs, survivors | A dead or presumed-dead member's seat stays VACANT for a while. Kin joins at the bottom as heir, toughened against whatever killed their relative, once the kill is settled. Survivors come back by temper and loyalty; the ambitious return a rank higher. | Working |
| Stories | Every member's GANGS dossier keeps a HISTORY WITH V. A survival stays secret (PRESUMED DEAD) until they return. WORLD > FALLEN lists V's dead enemies. | Working |
| Mercy | Leave a beaten nemesis alive for about 25 seconds and it counts as sparing them. One who fears V more than they hate V may text V and switch sides. | Working |
| V's crew | Crew members back V up when a hunter arrives. V can hand one back to the faction they left: that faction cools off and the member lives on at the bottom rank, hating V (25% die for good; a full bottom rank queues them). | Working |

### Factions and hierarchies

| Feature | What it does | State |
| --- | --- | --- |
| 13 factions | Tyger Claws, Maelstrom, Valentinos, 6th Street, Animals, Voodoo Boys, Scavengers, Mox, Wraiths, Barghest, Arasaka, Militech and NCPD, each with its own rank titles, names and chrome. | Working |
| Pyramids | Each faction has 1 head, 2, 3 and 5 ranked seats and at least 8 named recruits. Nobody climbs without an empty seat above. When a member dies, the best of the rank below steps up. | Working |
| Heads are boss fights | Every faction's head is the mod's own boss, male or female (13 identities, no borrowed game bosses), with the boss bar, their title and name, 10x health and three phases; at 66% and 33% they take no damage for 3 seconds, then call backup, raise a crew shield, enrage or heal once. Heads always have at least a 25% chance to survive and stay out of sight until V has earned them. | Working (own bosses: Needs testing) |
| Boss hunts | At 90% heat, once every rank under the head is worn down, the head comes for V in person (with a fair warning and a squad; by car only as a passenger and only if the body fits). Then 48 game hours before that gang's head can come again. At gold heat, purples and blues may give up where the head is. | Working (runner test 2026-12-09) |
| Characters | Temper, loyalty and ambition shift with beatings, escapes, infights, feuds and grief. Members have ties (kin, friends, rivals): kill someone's kin and they swear revenge. Ambitious, disloyal members betray the one above them or defect. | Needs testing |
| Infighting | Off-screen only: the loser drops a rank, nobody dies, heads are never touched. | Needs testing |
| Notices | Every notice about a gang starts with the gang's name as a header line. | Needs testing |

### Heat and the street

| Feature | What it does | State |
| --- | --- | --- |
| Heat | A meter per faction, shown as a percentage, in five stages (10, 25, 45 and 70 percent) that match the rank colours. The Heat speed setting (fast, normal, slow) makes gains and cooling bigger or smaller without changing the bar. Heat decides which ranks are about, how tough ordinary gangers are and who can be questioned. Hurting someone V has a lead on raises it a lot; killing ordinary gangers raises it a little (capped per minute). Leave a gang alone for 12 game hours and it cools (1% every 6 game hours on its turf, 2% elsewhere, at Normal; sleeping counts) and sends no new hunts until you hurt one of theirs again; fighting off its hunts doesn't restart that wait. | Working (heat speed, laying low, quiet gangs: runner test 2026-12-08) |
| Fixer heat texts | When a gang's heat changes stage, the fixer who knows that gang texts V: Wakako for the Tyger Claws, Regina for Maelstrom, the Scavengers and the Mox, Padre for the Valentinos, El Capitan for 6th Street, Mr. Hands for the Animals, Voodoo Boys and Barghest, Dakota for the Wraiths, Dino for Militech and the NCPD, Rogue for Arasaka (only fixers already in V's phone; Regina stands in). | Working (runner test 2026-12-08) |
| Street groups | Now and then a few of a local faction's gangers stand on the street (a circle or two knots facing in, named members up to the heat colour, never a head). They watch V when V comes near and only turn hostile if V provokes them. Most smoke, drink, use a phone, squat or lean on a bat (the game's own idles), stop to watch V and go back to it; with Street Cred presence some give up on the spot (hands up, kneel, cower). | Working (idles: Needs testing) |
| Full heat | At 90 percent a faction puts a contract on V: hit squads, turf hostile on sight, sell-outs, dearer vendors, bounty hunters, hostages. It lifts below 70 percent. Ways down: lay low, a sit-down through a fixer, work for their enemies at war, give them a lead on a rival, send a defector home. | Working (parts) |
| Standing | Each faction rates V per district (Known, Respected, Feared, Enemy). A faction that fears V sometimes loses its nerve; one that respects V calls off its small fry. | Working |
| Scenes and litter | Aftermath scenes get the game's own props: police tape and crime-scene lights at a killing, tape at an arrest, bottles and litter where a gang took a hideout. Gang-held hideouts near V have litter. All of it goes when V leaves. | Working (runner test 2026-12-08: the props are placed; how they look still needs testing) |
| Wars | Factions sour on each other until war breaks out. Wars show on the street: more groups in war districts (about 60% more), war gangs picked first, and both sides fight each other (the game's own AI, via war bands in the data files). Wars also raid hideouts, which change hands. | Needs testing |

### Information, leads and talking

| Feature | What it does | State |
| --- | --- | --- |
| Interrogation | Grab a ganger and hold them 3 seconds, or look at a downed one: tap **5** to Interrogate (they may refuse), **hold 5** to Jack in (a gamble whose odds follow V's Intelligence and cyberdeck; the burn-out may kill them or leave them a new scar). **F** is left for looting, which shows at once. They only give up the next rank up, and only once the heat has reached their colour. | Working |
| Fear | While you question someone a panel shows how they are holding up (Holding out, Wavering, Breaking), moved by aiming and chrome (hits no longer count, since a downed ganger has almost no health). Some people never talk; a broken captive may also offer a stash, eddies or a guard count. | Working |
| Leads | A lead holes up at a hideout. Track one in CONTACTS and it becomes a minor quest in the journal with a quest pin on the map and minimap (Living City switch **Journal jobs**; off, the old cyan "!"). Go there and they wait with their people, never placed within 60 m of V; the tracked pin moves onto them so the GPS route carries on. The camp stands on open ground, not in a building. Bounties, contracts and hostages are journal quests too. Leads you don't want can be dropped in CONTACTS (one, or all you aren't tracking). | Working (journal: Needs testing) |
| Leads sent by factions | A faction that wants V's help against its enemy sends the job through the fixer of the district V is in (Regina Jones, Wakako Okada, Padre, Dino Dinovic, El Capitan, Mr. Hands, Dakota Smith; Rogue elsewhere), each in their own voice, and a lead goes into LEADS ("The Valentinos sent you this") and pays eddies once V takes the target down. With **Journal jobs** on the offer comes in the fixer's own phone thread (Street work): reply yes to track it, and the fixer confirms the payment there. Only fixers already in V's phone are used. One fixer job at a time; an unanswered offer lapses after 4 game hours, and at most 3 offers come in a game day. | Working (phone: Needs testing) |
| Talking to vendors | A vendor's own choices get **Ask about the news** (free) and **Buy information** (a lead on a ranked gang member, 750, or 600 from an informant, once a day). More heat around them means more refusals; 400+ lines that don't repeat. Scene-based vendors (Claire) use **R** / **hold R** hints instead. | Working |
| Informants | Keep trading with a vendor and they become an informant: a warning before a hunter comes, and now and then a lead. | Working |
| Diplomacy | A sit-down with a faction through a fixer, or paying one nemesis to drop their grudge. | Working |

### People who remember V

| Feature | What it does | State |
| --- | --- | --- |
| Memory and opinion | Named characters keep the game's name; other vendors get a generated name. They remember being hurt or helped and word spreads through their district. Opinions drift back to neutral every 6 game hours. | Needs testing |
| Prices and greetings | Friends give up to 10% off, the wronged charge up to 15% more, and vendors open with a line that fits what they remember (170 lines). | Working |
| Texts and favours | Informants text thanks, friends ask a favour (hurt a faction within 18 hours for 400 eddies). "Text from NAME" with a phone sound; pop-ups can be switched off and the texts stay in CONTACTS. | Needs testing |
| Fondness | Close vendors (like 70+, 6+ visits) send warm texts, miss V after five days and greet V warmly. | Needs testing |

### Vehicles

| Feature | What it does | State |
| --- | --- | --- |
| Arrivals by vehicle | With **Gang vehicles** ON, hunts sometimes arrive by car or bike from a lane V can't see; the driver is in within seconds and they get out near V. | Working |
| Clashes, parked cars, gang traffic | Street clashes (more at war) bring rivals by vehicle, street groups park a car at the kerb, and gang cars and bikes join the game's own traffic near V, in their gang's colours (the mod's own copies of the liveries). Hitting one, or ramming it twice within 15 seconds, makes its riders hostile. | Needs testing |
| Civilian bikes | The game's traffic has almost no bikes, so the mod adds a few: now and then a plain bike with a civilian rider joins traffic out of sight (at most 3 near V). Switch off with `RealNRAGE.Traffic.CivBikes: 0`. | Needs testing |
| Civilian traffic | Civilians no longer drive gang-liveried cars or bikes: at start-up TweakXL makes every gang-livery vehicle record (Tyger Claws, corpo...) look like its plain twin, so the Tyger bikes become plain bikes in traffic too. Switch off with `RealNRAGE.Traffic.CleanGangLivery: 0` in `rules.yaml`. The log shows `traffic tweak:` and a `traffic census:` list with affiliations. | Needs testing |

### Menus and settings

| Feature | What it does | State |
| --- | --- | --- |
| GANGS | Every faction's pyramid, each member a card framed in their rank colour, a dossier on the member under the mouse, the latest fallen. | Working |
| WORLD | A paged feed of everything that happened, filtered by faction, and a standings list. | Working |
| CONTACTS | Five paged boxes: crew and people V knows (left), leads (middle), deals and messages (right). | Working |
| SETTINGS | Event density (normal / low / high), Hunt frequency (frequent / normal / infrequent), Heat speed (fast / normal / slow), Fondness, Text pop-ups, Gang vehicles, and **Respec V** (refunds every attribute point and perk; asks first). | Working |
| Pad support | LB / RB switch screens, LT / RT factions, d-pad to move, A to act, B back. Esc returns to the hub. | Working |
| Data files | War bands, car lists, chrome lists, own records (liveries, weapons, bosses) and tuning numbers live in `r6/tweaks/RealNRAGE/*.yaml` and load through TweakXL; looks, idle spots and journal entries are in `RealNRAGE.archive` (ArchiveXL). | Working (Build 32 data: Needs testing) |
| Languages | Journal and phone lines reach every game language, English until translated ([docs/LOCALIZATION.md](docs/LOCALIZATION.md)). Menus and notices are English only. | Needs testing |

![The GANGS screen: the Tyger Claws pyramid, head at the top, with the dossier on the right](docs/images/gang-screen-tyger-claws.jpg)

![Nameplate with the gold frame of a gang head](docs/images/nameplate-rank-frame.jpg)

Everything is saved **inside the game save**, so loading an older save rolls the world back with it.

## Requirements

Cyberpunk 2077 **2.50** on PC (Steam, GOG or Epic), with the frameworks below. Not 2.51 yet: they have no 2.51 release.

| Framework | Version tested | Why |
| --- | --- | --- |
| [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) | 1.31.1 | Loads native plugins |
| [redscript](https://github.com/jac3km4/redscript/releases/tag/v0.5.32) | **0.5.32**. Not 1.0.x yet: 1.0.4 rejects Codeware 1.21.6 at launch | The language the mod is written in |
| [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) | 1.21.6 | Spawning, game callbacks, UI |
| [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197) | 1.12.2 | Loads the mod's data files (`r6/tweaks/RealNRAGE/*.yaml`): war bands, gang car lists and tuning numbers. Without it the mod runs on built-in numbers, but gangs at war will not fight each other |
| [ArchiveXL](https://www.nexusmods.com/cyberpunk2077/mods/4198) | 1.28.13 | **Required.** Loads the mod's asset archive (`archive/pc/mod/RealNRAGE.archive`): gang looks, idle spots, fixer jobs in the journal and texts on the phone |
| [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) | 1.38.1 | Optional: only for the developer keys and the mod's log |

## Installation

1. **Back up your saves**: `%USERPROFILE%\Saved Games\CD Projekt Red\Cyberpunk 2077`.
2. **Install the requirements** above (RED4ext, redscript, Codeware, TweakXL, ArchiveXL), by their own instructions. Cyber Engine
   Tweaks is optional but needed for the log file when you report a problem.
3. **Install the mod with the installer.** On this page click **Code > Download ZIP**, extract it anywhere and
   double-click **`install.bat`**. It will:
   - ask where your game is and show you how to copy the folder's address (the folder that holds `bin` and `r6`),
   - check that the requirements are there and warn you if not,
   - show a link to the exact code it is about to install and ask before it does,
   - copy the mod in.
4. **Start the game and load a save.** The scripts compile at launch, so the first start takes a little longer. Every
   faction's hierarchy is generated the first time a save loads, or as soon as you open GANGS.

No Git is needed. Prefer to do it by hand? Copy everything inside the ZIP's `mod\` folder into the game folder,
merging folders. (`tools\deploy.ps1` does the same for developers.)

### Check it worked

- No redscript error window at start-up. If one appears, the full message is in `<game>\r6\logs\redscript_rCURRENT.log`.
- The main menu shows **GANGS**, **WORLD** and **CONTACTS** buttons (and **SETTINGS** below them).
- With CET installed, `<game>\bin\x64\plugins\cyber_engine_tweaks\gamelog.log` has `[RealNRAGE] rules self-test: all passed`.
  The log is written when the game closes.

### Updating and uninstalling

- **Update:** close the game and run `install.bat` again. If GitHub has a newer version it shows a link to what changed
  and asks before installing anything.
- **Uninstall:** run `tools\install.ps1 -Uninstall`, or delete `<game>\r6\scripts\RealNRAGE\`,
  `<game>\r6\tweaks\RealNRAGE\`, `<game>\archive\pc\mod\RealNRAGE.archive` and `.archive.xl` and, if present, `<game>\bin\x64\plugins\cyber_engine_tweaks\mods\RealNRAGE-dev\`.
  Saves made with the mod are expected to load without it (its saved data is left unused), but this hasn't been
  tested yet: keep your backup.

### Reporting a problem

Quit the game first (the mod's log is only written when the game closes), then attach these two files to an issue:

- `<game>\r6\logs\redscript_rCURRENT.log` (compile log)
- `<game>\bin\x64\plugins\cyber_engine_tweaks\gamelog.log` (the mod's log, needs Cyber Engine Tweaks)

Say what you were doing and roughly when.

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
  tap **5** to Interrogate (they may refuse), **hold 5** to Jack in (a gamble; a burn-out may kill them). **F** loots as usual.
- At a vendor, pick **Ask about the news** (free) or **Buy information** (a lead, 750 eddies, 600 from an informant,
  once a day each) from their choices, or **R** / **hold R** where the control hints show them. The more heat the gangs
  around them have, the likelier they won't talk.
- Leads appear in CONTACTS. Track one and it becomes a journal quest with a quest pin on the map (with the Living City switch
  **Journal jobs** off, a cyan "!" instead; select it and Track Waypoint for a route). Go there and the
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

## Settings

Open **SETTINGS** from the main menu screen (the button under GANGS / WORLD / CONTACTS). Choices are saved with the game.

| Setting | Does |
| --- | --- |
| Event density | Normal, low or high: stretches the gaps between world events and street groups (1x / 2x / 0.6x). |
| Hunt frequency | Frequent, normal or infrequent: the hunt cooldown and the random window are 5, 10 or 20 minutes. |
| Heat speed | Fast, normal or slow: how big each heat gain and cooling step is (a bar of 100, 500 or 1000 points). The bar and your heat percentage do not change when you switch. |
| Fondness | ON/OFF: warm texts and greetings from close vendors. |
| Text pop-ups | ON/OFF: whether texts pop up on screen (they always stay in CONTACTS). |
| Gang vehicles | ON/OFF: hunts, clashes and gang traffic by car or bike, and parked gang cars. |
| Respec V | Refunds every attribute point and perk after asking. |

## Developer keys (Cyber Engine Tweaks)

Bound in the CET overlay under Bindings > RealNRAGE-dev. The table shows the keys bound on the dev PC for the Build 32
test, chosen to avoid the game's own keys (F1, F3, F4, F5 quick save, F9 quick load) and Steam's F11 and F12. On a
compact keyboard without Insert, Del or the page keys, bind those hotkeys to other free keys.

| Key | Does |
| --- | --- |
| Del | A street group of a local faction turns up near V now (`rn_dev_street`) |
| unbound | An NCPD patrol drives to V's spot like after a brawl (`rn_dev_cops`; bind it in CET's Bindings menu) |
| F8 | Everyone in the street group gives up where they stand (`rn_dev_surrender`) |
| F6 | A fixer passes on a gang's bounty now: phone thread and journal (`rn_dev_fixer_job`) |
| F7 | An aftermath scene with its props 20 m ahead: killing, arrest, takeover in turn (`rn_dev_scene`) |
| `/` | The angriest waiting nemesis below rank 4 joins V's crew (`rn_dev_crew`) |
| PgUp | A crew member is taken hostage (`rn_dev_hostage`; needs crew) |
| Insert | A private contract offer (`rn_dev_contract`) |
| End | A headline (`rn_dev_headline`) |
| PgDn | An NCPD raid on the nearest raidable hideout (`rn_dev_raid`) |
| `-` | The faction that hates V most goes to war with its main rival, then the streets move on once (`rn_dev_war`) |
| (unbound) | Bind in the overlay if needed: `rn_hunt_now` (angriest nemesis hunts V now), `rn_promote` (climbs a rank), `rn_open_seat` (a head dies), `rn_boss_test` (next faction's head comes after V), `rn_boss_sex` (boss tests use the head's own sex / male / female), `rn_boss_phase` (the boss in the fight drops to his next phase), `rn_boss_state` (prints the boss fight's phase, health and shield), `rn_dev_informants`, `rn_dev_standing` (+10 fear), `rn_world_tick` (one round of off-screen life), `rn_dev_text`, `rn_dev_drive` / `rn_dev_drive_bike` (drive test, log `drive test:`), `rn_dev_lucky` (next left-for-dead survives), `rn_dev_heat_text` (the fixer's text for a heat stage change of the angriest faction, now), `rn_dump` (every record to the log), `rn_clear` (delete every record in this save) |
| (unbound) | `rn_hierarchy` / `rn_hierarchy_next`: old developer hierarchy window / next faction in it |

## Status

| Phase | What | State |
| --- | --- | --- |
| 0 | Repo, dev setup, early experiments (spawn, save, downed NPCs; code since removed) | Done |
| 1 | The nemesis loop, nameplates, chrome per rank, names | Done (Tyger Claws first, now all factions) |
| 2 | Every faction and its hierarchy, boss heads, interrogation and leads, informants, mercy and V's crew, people V knows, district standing, diplomacy, messages; GANGS, WORLD and CONTACTS screens | Tested in game |
| 3 | A city that moves without V: wars, hideouts and turf, ties and revenge, betrayal, minds, rumours, news; full heat; stories; downed interrogation; talking to vendors; heat decides who is about | Mostly working in game; long-save performance check still to do |
| 4 | NPC consistency (named-role NPCs keep an identity, remember V, hold opinions, talk and spread rumours; romance is one part), then polish and the Nexus release. Local AI and voice are out of scope | Built; people, texts and settings working, rest needs testing; Nexus release polish still to do |
| 5 | Data layer (TweakXL files for wars, car lists, tuning and own records; an ArchiveXL archive for looks, idle spots and journal jobs) plus vehicles: hunts, clashes and gang traffic by car or bike, civilian traffic clean-up | Hunts by car working; Build 32 data layer built, needs testing |
| 6 | Jack-in odds that depend on V's Intelligence and cyberdeck | Done in Build 31 |

Design notes and play test results: [docs/PHASE1.md](docs/PHASE1.md), [docs/PHASE2.md](docs/PHASE2.md), [docs/PHASE3.md](docs/PHASE3.md). Dev PC setup: [docs/SETUP.md](docs/SETUP.md).

## Layout

```
CHANGELOG.md        every build since the start, newest first
mod/                 mirrors the game folder; copied into the game as-is
  r6/scripts/RealNRAGE/Core/      saved records and their stories, rules (self-tested), names, titles, vendor talk lines,
                                  chrome tables, boss records and boss hunt rules, gang members' texts, the street (standing, people,
                                  texts), turf (hideouts, relations, wars)
  r6/scripts/RealNRAGE/Nemesis/   the director (hunts, the hierarchy, hideout camps), WorldSim (Phase 3 off-screen world),
                                  Downed (questioning downed gangers), Talk (talking to vendors) and BossFight (boss phases)
  r6/scripts/RealNRAGE/Hooks/     game hooks, one per file (map pin colour, vendor choices, hub buttons, nameplates...)
  r6/scripts/RealNRAGE/UI/        the GANGS, WORLD and CONTACTS menu screens (MenuScreen, GangPage, WorldPage,
                                  ContactsPage, Widgets, Story: history lines)
  r6/tweaks/RealNRAGE/            TweakXL data: relations, rules (tuning, car lists), chrome (records per tier), bosses
  archive/pc/mod/                 RealNRAGE.archive + .archive.xl (ArchiveXL): looks, idle spots, journal and texts;
                                  built by tools/pack.ps1, committed so the installer gets it
  bin/x64/plugins/cyber_engine_tweaks/mods/RealNRAGE-dev/   developer keys (CET), not for players
docs/
  images/            screenshots used in this README
  PLAN.md            the plan, summarised, with a link to the full plan doc
  PHASE1.md          how the systems work, and play test results
  PHASE2.md          Phase 2: interrogation, crew, standing, informants, diplomacy, and the decisions behind them
  PHASE3.md          Phase 3: hideouts, wars, ties, betrayal, minds, rumours, budgets, and the decisions behind them
  PHASE4.md          Phase 4: people, opinions, texts, fondness, settings
  PHASE5.md          Phase 5: the TweakXL data layer and vehicles
  LOCALIZATION.md    which text can be translated, and how to add a language
  TEST_PLAN_BUILD32.md  the in-game test plan for Build 32 (data layer)
  SETUP.md           setting up a dev PC from nothing
  spikes/PHASE0.md   Phase 0 experiments and results (history; the code is gone)
  decisions/         decisions and why
install.bat          one-step installer and updater for players (runs tools/install.ps1)
tools/install.ps1    finds the game folder, asks, installs, checks for updates, can uninstall
tools/deploy.ps1     copy mod/ into the game for developers, optionally launching it
tools/lint.sh        type-check mod/ against the game's compiled scripts, no game needed; also checks every
                     faction has chrome records and names
tools/assets/        asset sources: Python that writes WolvenKit JSON (looks, idle anchor, journal, text) and the
                     .archive.xl; tools/pack.ps1 converts and packs them with the WolvenKit CLI
tools/gen/           generators for Core/Names.reds, Core/Chrome.reds, Core/Epithets.reds (earned titles),
                     Core/Dialogue.reds (vendor talk lines) and Core/GangTexts.reds (gang members' texts, from tools/gen/gangtexts/)
```

## Licence and credits

MIT, see [LICENSE](LICENSE). Built on [RED4ext](https://github.com/WopsS/RED4ext),
[redscript](https://github.com/jac3km4/redscript), [Codeware](https://github.com/psiberx/cp2077-codeware),
[TweakXL](https://github.com/psiberx/cp2077-tweak-xl), [ArchiveXL](https://github.com/psiberx/cp2077-archive-xl),
[WolvenKit](https://github.com/WolvenKit/WolvenKit) (build tool) and
[Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks). Cyberpunk 2077 belongs to CD PROJEKT RED.
This is a fan project, not affiliated with or endorsed by them.

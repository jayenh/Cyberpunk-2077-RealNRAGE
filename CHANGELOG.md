# Changelog

Every build that reached GitHub, newest at the top, back to the first commit, in the same format as the README's
Latest changes (the README shows only the last five). Each build is one merged pull request, with the date it went out.
How each system works is in `docs/` (PLAN, PHASE1 to PHASE5, LIVING_CITY).

**State**: **Working**: seen working in a play test. **Needs testing**: built and checked by the compiler, not yet
confirmed in game. **Replaced in Build N**: changed later, see that build. **Removed**: taken out.

### Build 40 (2026-12-15): read it to the end

| Feature | State |
| --- | --- |
| **Notices really stay up for their full time**: the game's message widget plays its own subtitle animation, which faded our notices a few seconds in, whatever time they asked for (Build 36's hold only covered the text and the layers above it). For our notices that animation now plays its fade-in, then stops, and every part of the message panel is held fully visible until the notice's time is up; then the whole notice fades out over 0.6 s. A loop that restarted the animation every frame while a notice was up is gone. The game's own messages are untouched | Needs testing (runner test 2026-12-15: two 22 s notices fully visible every half second, all 11 panel parts held, gone 2 s after their time) |

### Build 39 (2026-12-15): heard in the heat of it

| Feature | State |
| --- | --- |
| **Interrogation results always show**: "talks", "won't talk", what a captive gives up (eddies, a stash, guards), recruit answers and jack-in results no longer wait behind other notices or get dropped from the queue (8 at most) after a busy fight. They show at once, over an ordinary notice, which comes back afterwards without a second phone sound | Needs testing (runner test 2026-12-15: a real "won't talk" and a real "talks" showed within 0.25 to 0.53 s over a full queue) |
| **Backup calls always show**: the notice that a gang has called for backup, and V's crew answering V's call during a hunt, skip the notice queue in the same way | Needs testing (runner test 2026-12-15: a test backup notice cut in with its gang header; a real backup call has not been seen yet) |

### Build 38 (2026-12-15): game 2.51

| Feature | State |
| --- | --- |
| **Game 2.51 support**: the mod now targets Cyberpunk 2077 2.51 with RED4ext 1.32.0, Codeware 1.22.1, TweakXL 1.13.1, ArchiveXL 1.29.1 and (optional) Cyber Engine Tweaks 1.39.2. redscript stays on 0.5.32. No mod code changed: the scripts compile cleanly against the new frameworks. The 2.50-only warning at the top is replaced by a 2.51 notice | Needs testing |

### Build 37 (2026-12-11): every head their own

| Feature | State |
| --- | --- |
| **Boss outfits from the game's own garments**: each of the 26 bosses (13 gangs, male and female) wears an outfit of their own, put together by ArchiveXL from pieces the game already has for that gang and body, so a head stands out from the gangers around them. The outfit replaces whatever look the head had before taking the seat (`Boss.OwnLooks`) | Needs testing (runner test 2026-12-11: every boss spawns in their outfit; clipping still to be checked by eye. From far away the game's low-detail model still shows the plain outfit, and the NCPD male outfit only changes colour) |
| **Signature moves**: every gang has 4 moves (Ghost Step, Chrome Plating, Mantis Lunge and so on), and each head rolls 2 of them for life, one for each phase at 66% and 33%. A notice gives the move's name and its tell, the boss bar shows the phase and move, and the head shouts a line from the game's own voices as it starts. GANGS lists a head's moves with a short summary once V has fought them or got a lead on them (`Boss.*Seconds`, `Boss.Armour*`, `Boss.BlinkDistance`) | Needs testing (runner test 2026-12-11: every gang's 4 moves, the blink lands beside V; the fight feel still needs testing) |
| **N54 news after a boss fight**: about 30 game minutes later (`Boss.NewsDelayGameHours`) a headline names the place (sub-district and district) and says whether the head survived. When the head died, a second headline names the heir once they take the seat. 5 headlines per gang for each kind | Needs testing (runner test 2026-12-11) |
| **Boss rewards**: a head V kills in a boss fight drops the gang's named weapon (13 of them, painted with the game's own finishes) and carries a shard with 5,000 eddies and 2 leads on lieutenants (`Boss.DropWeapon`, `Boss.ShardEddies`, `Boss.ShardLeads`). The gang's heat drops by half the bar (`Boss.HeatDropOnDeath`), and the heir texts V, naming the boss V killed | Needs testing (runner test 2026-12-11) |
| **Heads learn**: a head who survives comes back with 50% resistance to whatever hurt them most (`Boss.CounterResistance`), shown in red on GANGS | Needs testing (runner test 2026-12-11) |
| **The Mox are women only**: every Mox, from recruit to head, is a woman. Men the game dresses as Mox never get a place in the hierarchy, no man defects to the Mox or is sent back to them, and a man still holding a Mox seat in an older save leaves quietly when it loads (a woman steps up) | Needs testing |

### Build 36 (2026-12-10): say it plainly

| Feature | State |
| --- | --- |
| **Warning texts say it outright**: every "I'm coming" and "I'm back and coming" text now says plainly that the sender is coming for V (about 1,000 lines reworded across all 13 gangs), every "I'm back" text says the sender survived (136 reworded), and four contact texts that read vaguely now name the gang. Line order is unchanged, so old saves keep their texts | Needs testing (runner test 2026-12-10: right gang and personality, no repeats) |
| **N54 NEWS headlines in the WORLD feed**: each headline is added to WORLD word for word, labelled N54 NEWS, and the pop-up is built from that same entry, so the two always match | Needs testing (runner test 2026-12-10: three headlines in WORLD word for word) |
| **Rank 1 never holds more than 8**: every rank's count is checked on load and every tick; extra recruits wait quietly off the ladder and take the next free grey seat, keeping anyone with a history with V or a tracked lead. Empty seats above are still held 12 game hours before they refill | Needs testing (runner test 2026-12-10: a save with 17 Tyger Claws greys went to 8 on the first tick) |
| **Notices stay up for their full time**: a new notice waits for the one on screen instead of replacing it (up to 8 queued), and they stay up longer: at least 10 s, texts up to 24 s, leads and rewards 20 to 28 s. The game's message widget no longer fades them out early; the game's own messages work as before | Replaced in Build 40 (the queue and times stay; the hold that keeps notices on screen was rebuilt. Since Build 39 interrogation results and backup calls skip the queue) |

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
| **Scenes with props**: police tape and crime-scene lights at a killing, tape at an arrest, bottles and litter where a gang took a hideout; litter at held hideouts near V | Needs testing |
| **Jobs in the journal**: leads, bounties, contracts and hostages are minor quests with a quest pin, completed or failed by what happens; no more pop-ups for them | Needs testing |
| **Fixers text the job**: a fixer's bounty arrives in their own phone thread, V replies yes or no, and the fixer confirms the payment there | Needs testing |
| **Every game language** gets the journal and phone lines (English until translated, never bare keys); lines are checked for stray spaces and length | Needs testing |
| **ArchiveXL is now required** (it loads the mod's asset archive) | Needs testing |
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
| **Fixers text heat changes**: when a gang's heat moves to another stage, up or down (grey, green, blue, purple, gold), the fixer who knows that gang texts V in their own voice: calm at the low stages, alarmed at gold, relieved on the way down (3 lines per fixer per change, 8 for Regina, who also stands in for fixers V hasn't met with her own "not my usual crowd" lines: 256 in all; a fixer never repeats one of their last 3 lines for the same change). One text per gang per game hour at most; a run of kills sends one text for where it ended. `Heat.FixerTexts: 0` turns it off | Needs testing |
| **Laying low cools twice as fast**: leaving a gang alone for 12 game hours now cools it 1% every 6 game hours on their turf and 2% elsewhere at Normal (was 0.5% / 1%); fast 2% / 4%, slow 0.6% / 1.2%. Sleeping and skipping time count (`Heat.LayLowOnTurf` / `LayLowOffTurf`) | Needs testing |
| **Leave a gang alone and its hunts stop**: once V hasn't hurt a gang for 12 game hours (the same wait that starts laying low), it sends no new hunts until V hurts one of theirs again; a hunt already under way plays out. Logged as `hunts: the <gang> have gone quiet` and `V hurt the <gang> again`. `Hunt.QuietAfterLayLow: 0` turns it off | Needs testing |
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
| **Jack-in odds** follow V's Intelligence and cyberdeck | Needs testing |
| **NCPD that picks sides**: raids on gangs that do not pay, and a paid tip-off in CONTACTS | Needs testing |
| **Corp crackdowns** on gangs at war with Arasaka or Militech | Needs testing |
| **Quest-aware spawns**: hunts, lead camps and street groups wait while you are actively on a main or side quest objective; a quest that is only tracked as "go here to start" does not hold anything back | Needs testing |
| **Crew arrive on a call**: in about 6 of 10 hunts a crew member texts "I'm on my way" in their gang's voice, then turns up about 10 seconds later | Needs testing |
| **Escapes always survive**: a cloaked ganger who gets away lives, hardened and adapted to what hurt them | Needs testing |
| **Vendors greet you**: step up to a vendor and they may say something first (what they remember of you, the district's mood or the latest news) | Needs testing |
| **Respec uses the game's own reset**, so perks refund properly and looted cyberware capacity is kept | Needs testing |
| **Fixes**: a fixer lead is never the person you just beat (it paid out at once), interrogation hints wrap, no hunts or prompts while you play Johnny, news no longer reports promotions, settings pages have a page bar | Needs testing |

Details and decisions: [docs/LIVING_CITY.md](docs/LIVING_CITY.md). Every part has a switch in CONTACTS > Settings > Living City switches.

### Build 30 (2026-12-07): nobody stands on the road

| Feature | State |
| --- | --- |
| **Gang members no longer spawn on roads**: hunts, street groups, clashes and camps pick spots off the traffic lanes, and anyone who gets out of a gang car onto the road walks to the pavement | Needs testing |

### Build 30 (2026-12-06): faster ticks, smaller saves, dead code removed

| Feature | State |
| --- | --- |
| **Saves stop growing**: gang members who die off-screen are cleared from the save again once nobody remembers them. The clean-up had stopped for good once the news feed filled up; older saves are cleaned when they load | Needs testing |
| **Lighter background work**: the 10-second tick counts each gang's ranks in one pass, names are worked out once instead of every time they're shown, the downed-ganger and vendor prompts share one check, and gang look templates no longer all stay loaded | Working |
| **Unused code removed** (left over from earlier builds); nothing you can see should change | Working |
| **Rules self-test fixed**: one check still used the old 0 to 100 heat scale from before Build 28 and logged `1 FAILED` at start-up; the game itself was unaffected | Needs testing |

### Build 29 (2026-12-06): hunts stay out of apartments

| Feature | State |
| --- | --- |
| **No hunt starts while V is in an apartment**: the default Megabuilding apartment was not seen as safe (the game calls it a public zone), so a hunt spawned at the door. The mod now also uses the game's own safe-interior check | Needs testing |

### Build 28 (2026-12-06): fixers pass on gang jobs, heat speed, vendor voices

| Feature | State |
| --- | --- |
| **Fixers pass on gang jobs**: when you hurt a gang's enemy, the gang's lead and reward reach you as a text from the fixer of the district you're in (Regina Jones, Wakako Okada, Padre, Dino Dinovic, El Capitan, Mr. Hands, Dakota Smith; Rogue elsewhere), each in their own voice | Needs testing |
| **Heat speed setting** (CONTACTS > Settings): fast, normal or slow. The heat bar and its percentages never change and your heat stays at the same percentage when you switch; the setting only changes how big each gain and each cooling step is (a bar of 100, 500 or 1000 points; sizes in `rules.yaml` as `Heat.BarFast`, `BarNormal`, `BarSlow`). Stages sit at 10, 25, 45 and 70 percent, a contract at 90. GANGS and the sit-down text show percentages (GANGS to a tenth, so a slow bar still shows each change). Every gain and cooling step goes through the speed once: fast is the old 1-100 system, normal 5x slower, slow 10x slower; cooling has its own softer scale (`Heat.CoolFast/CoolNormal/CoolSlow`: 1x, 2x and about 3.3x slower); the start-up log prints this per speed and a self-test checks it | Working |

### Build 27 (2026-12-06): calmer hunts, safer interrogation, tidier leads

| Feature | State |
| --- | --- |
| **Nothing is sent after V during a dialogue, a scene or a shop visit**, nor for 30 seconds after (no hunts, camps or street groups; crew only comes with a hunt) | Needs testing |
| **Hit no longer scares a downed ganger**: they have almost no health, so a fist, bat or bullet could end the talk. Fear comes from aiming and chrome only, and the panel says not to shoot | Needs testing |
| **Spawns must be reachable on foot**: a spawned person is placed only where a short walk leads to the spawn spot (no overhangs beside bridges); street clashes check the walk to V too | Needs testing |
| **Leads**: at most 8 open leads (the oldest unfollowed one drops), an unfollowed lead goes cold after 24 game hours, and a faction offers at most one lead per game hour (`Leads.Max`, `Leads.ExpireGameHours`) | Needs testing |
| **Viktor, Claire, Misty and Yoko speak in their own voices for everything**: first meeting, refusals, prices, news, leads, memories of V. Their lines are used only by them (about 300 lines) | Needs testing |
| **Vendor talk has Night City flavour**: street vendors and every other line pool use slang (choom, preem, gonk, eddies, flatline) | Needs testing |
| **Hub buttons sit a little lower** so the Inventory and Character dropdowns no longer cover them | Needs testing |

### Build 26 (2026-12-06): crew recruiting, Arasaka and Barghest cars

| Feature | State |
| --- | --- |
| **Recruit a downed ganger**: a new control hint, **[1] Recruit**, offers a place in your crew. The chance comes from their fear and is always low (6% at most, less for higher ranks, never for faction heads, none if hate outweighs fear). One offer per ganger; a refusal costs them some fear | Needs testing |
| **Crew is capped at 4** (was 6); this also applies to defection after sparing | Needs testing |
| **Lead and reward popups stay up longer** (at least 14 seconds) | Needs testing |
| **Arasaka and Barghest vehicles**: Arasaka uses its Columbus and Cortes records; Barghest uses the plain Colby, Supron and Quartz (civilians still drive them). Militech, Mox and NCPD got theirs in Build 25 | Needs testing |
| **Vendor talk no longer re-fills the vendor's choices after a purchase** (a crash was seen opening a vendor's inventory right after buying info); `Talk.RefreshChoices` in rules.yaml switches it back on | Needs testing |

### Build 25 (2026-12-06): faction vehicles, no overlapping spawns

| Feature | State |
| --- | --- |
| **Militech, Mox and NCPD drive their own vehicles** (the Militech truck, the Mox Mahir, police cars) instead of the civilian cars. Arasaka and Barghest still need verified vehicle names | Needs testing |
| **Backup no longer spawns on top of the nemesis**: it stands on an evenly spaced ring 3 to 4 m around him, clear of the squad member | Needs testing |

### Build 24 (2026-12-06): hunt timing and a pool of two per gang

| Feature | State |
| --- | --- |
| **Hunts come at a random moment**: after a hunt starts there is a cooldown (game minutes), then the next one starts at a random moment in the next window (real minutes), then the cycle repeats. New setting **Hunt frequency**: frequent 5, normal 10, infrequent 20 minutes for both (numbers in `rules.yaml`) | Needs testing |
| **The same member does not loop**: after a hunt begins they cannot hunt again for an hour of game time at normal (half at frequent, double at infrequent), and go to the back of their gang's queue | Needs testing |
| **At most two hunters per gang at a time**: other members queue (oldest first) and wait their turn; a member who has hunted, however it ended, goes to the back of the queue. It does not stop them returning to their seat or appearing on the map | Needs testing |
| **Nobody already on the map hunts**: a gang member standing in a street group is never sent as a hunter (no duplicate, no despawn and respawn) | Needs testing |

### Build 23 (2026-12-06): README rewrite, civilian traffic, longer notices

| Feature | State |
| --- | --- |
| **README rewritten**: Latest changes, a Features section kept up to date every build, then Requirements, Installation and the rest | Working |
| **Civilian traffic clean-up**: gang-livery vehicle records (Tyger Claws, corpo...) look like their plain twins, so civilians never drive gang cars and the Tyger bikes become plain civilian bikes (needs TweakXL; off switch in `rules.yaml`) | Needs testing |
| **Traffic census shows each vehicle's affiliation** (`traffic census: <record> affiliation <gang>`) | Needs testing |
| **Notices stay up 2 seconds longer** (7 to 16 s depending on length), so long lead texts can be read | Needs testing |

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
| **Early test code removed**: the Phase 0 spike code (`Spikes/`, the F2/F7 spawn keys, the downed-NPC reports) and the TweakXL spike file are gone. Nothing you can see changed | Working |
| **TweakXL no longer needed** | Replaced in Build 20 (the TweakXL data layer) |

### Build 17 (2026-12-05): safe-space fixes

| Feature | State |
| --- | --- |
| **Hunts wait until the game reports V's zone**: right after a load the zone reads "unset", so nothing spawns until a real zone is reported (a hunt used to start while V was already in an apartment) | Working |
| **Hunters give up in a safe place**: if V stays 6 seconds in an apartment, Lizzie's or the Afterlife, an active hunt is called off | Working (apartment door fixed in Build 29) |
| **The hunt log line shows V's zone** at the start (2 = safe) | Working |

### Build 16 (2026-12-05): Phase 4 start, spawn safety, pacing

| Feature | State |
| --- | --- |
| **People remember V**: named characters (Claire at the Afterlife and others) keep the game's own name; only unnamed vendors get generated names. Vendors remember being hurt or helped (word spreads through the district), set prices by opinion (friends up to 10% off, wronged up to 15% more) and open with a line that fits (170 new lines) | Working |
| **Texts and favours**: informants text thanks; friends ask a favour (hurt a named faction within 18 hours, 400 eddies) and pay. Texts show "Text from NAME", stay up 5 to 14 seconds and play the phone sound (47 new lines) | Working |
| **Spawn safety**: street groups 32 to 55 m away, camps at 110 m, backup and squads snapped onto the navmesh; nothing spawns in safe zones, for 2 seconds after a load, or for 15 to 75 seconds after leaving a safe place | Working (camp distance replaced in Build 32) |
| **Pacing**: one hunt at most every 5 minutes, any event start holds the next for 3 minutes, calm street groups leave after 8 minutes; the off-screen world ticks hourly with smaller chances, so events come one at a time | Replaced in Build 24 (hunt timing) |
| **Dev key** PgUp (`rn_dev_text`): a test text from a vendor | Working |

### Build 15 (2026-12-05): hub button spacing

| Feature | State |
| --- | --- |
| **GANGS / WORLD / CONTACTS buttons** spaced about 105 apart and centred in the empty band above SKIP TIME | Working (moved lower in Build 27) |

### Build 14 (2026-12-05): characters, infighting, queues, vendor names

| Feature | State |
| --- | --- |
| **Hub buttons** placed on a canvas so they no longer touch | Replaced in Build 15 |
| **Vendors have names** (made from their id, nothing saved): CONTACTS lists "Hana Mori, Clothing Vendor". Leads no longer say "a None hideout" once their hideout was cleared | Working |
| **An emptied gang draws its head out**: when ranks 2 to 4 have nobody active, the head may hunt V without a lead or the last heat stage | Working |
| **Returning survivors act in character**: by temper and loyalty they hunt V at once or quietly take their seat back; ambitious ones come back a rank higher | Working |
| **Infighting**, off-screen and more likely at the bottom (12 / 8 / 4 / 2% per world turn by rank): the loser drops a rank and someone from below steps up; nobody dies and heads are never part of it | Working |
| **Characters change**: beatings, cheated deaths, infights, feuds and a tie's death shift temper, loyalty and ambition | Working |
| **Heads are untouched by world events that don't involve V** (arrests, feuds, off-screen deaths, betrayal) | Working |
| **Handing over a crew member**: 25% chance the gang kills them for good; if the old gang's bottom rank is full they queue for a place, with a message when they queue and when they join | Working |
| **Making sure of a body rolls survival silently**; hunts wait while a street group is about | Working |

### Build 13 (2026-12-05): spacing, hunts and street groups, no sure deaths

| Feature | State |
| --- | --- |
| **Hub buttons** 410 wide with 45 gaps, centred between SKIP TIME and DATABASE; menu content centred | Replaced in Build 14 |
| **A hunt waits for the street group**: no hunt starts while a street group the mod spawned is about, so hunters and a street group no longer fight on arrival | Working |
| **Making sure of a body still rolls survival**: nobody is ever sure to be dead and V is told nothing | Working |
| **Personal link cable on V's wrist before a jack-in result**: could not be shown without a device and broke jacking in | Removed |

### Build 12 (2026-12-05): spawn spots, CONTACTS button, jack-in odds

| Feature | State |
| --- | --- |
| **Spawn rework**: hunters, street groups and rival clashes appear on V's own level, under the same kind of cover, out of sight, with a walkable route to V, never inside a building above or below; random direction all round V | Working (refined in Builds 27 and 30) |
| **CONTACTS button** on the main menu hub: GANGS, WORLD, CONTACTS | Working |
| **Jack-in is harder**: intel chance 55% minus 8% per rank (at least 15%); burnout gives no intel | Replaced in Build 31 (odds follow Intelligence and cyberdeck) |
| **No spoilers**: the "is down, not out" message after a beating is gone | Working |
| **Loot stays hidden** while the fear panel still offers a question | Replaced in Build 32 (loot shows at once) |

### Build 11 (2026-12-05, PR #10): a living world

| Feature | State |
| --- | --- |
| **Fights V witnesses between factions count**: they sour relations, show in WORLD as BRAWL and can name a lead | Working |
| **Street groups come more often**, sometimes with a rival gang arriving to fight them | Working |
| **Nobody is sure to be dead**: even certain kills roll survival silently | Working |
| **The loot prompt returns straight after an interrogation** | Replaced in Build 32 (loot shows at once) |
| **The lead route starts when the map opens** (no hover needed) | Working |

### Build 10 (2026-12-05, PR #9): fear, jack-in gamble, heat pace

| Feature | State |
| --- | --- |
| **Fear and intimidation**: a panel on a downed ganger with a fear meter and a word (HOLDING OUT / WAVERING / BREAKING / WON'T TALK). Each person has their own capped profile and some never talk; one who breaks can also give eddies, a stash or the guard count at a hideout | Working (keys changed in Build 32) |
| **Shots and hits raise fear** | Replaced in Build 27 (aiming and chrome only) |
| **Jack-in is a gamble**: a burnout (Synapse Burnout animation) gives no intel and need not kill; survivors adapt to it | Working |
| **Street groups are hostile but unaware**, so the game's own awareness decides when they notice V | Working |
| **Heat builds and cools at half speed** | Replaced in Build 28 (heat speed setting) |
| **Lead pin reads "Lead: name"** and tracks for GPS when selected on the map | Working |

### Build 9 (2026-12-05, PR #8): heat decides who is about

| Feature | State |
| --- | --- |
| **Street groups with named members up to the heat colour**; questioning reveals only the next rank up; anyone revealed can always be tracked | Working |
| **Street groups stand in circles or knots** facing each other, with varied gangers | Working |
| **Vendor talk subtitle** under the choices with the speaker's own name; tracked leads always get a pin | Working |
| **Leads never hide out on top of V**; CONTACTS gives distance and direction; jack-in stays available after a refusal | Working |

### Build 8 (2026-12-05, PR #7): Phase 2 and 3 in one go

| Feature | State |
| --- | --- |
| **Stories**: unconfirmed kills with body checks, hidden survivals (PRESUMED DEAD), comebacks with adaptations and 355 earned titles, escapes, vacant seats, heirs who start at the bottom | Working |
| **A world that moves**: relations and wars, hideout raids and resettling, ties and revenge, betrayal, defection, rumours | Working |
| **Full heat**: contracts, hit squads, bounty hunters, hostages, dearer vendors, and ways to bring heat down | Working |
| **Talking to vendors**: news and bought leads (750 eddies), over 400 non-repeating lines, refusals by local heat | Working (news free since Build 32) |
| **Interrogating downed gangers** with [F] / [Hold F] | Replaced in Build 32 (the 5 key) |
| **Cyan lead pins** on the map and minimap; hand over a crew member | Working |
| **Leads hole up at hideouts** learned from the game's own gangers; notices wait for the menus to close and go in WORLD | Working |

### Build 7 (2026-12-04, PR #6): GANGS and WORLD redesign

| Feature | State |
| --- | --- |
| **Game-style menu section** with GANGS and WORLD pages, faction tabs, the same card layout on every tab, controller support | Working |
| **WORLD feed** with filters and clickable standings | Working |

### Build 6 (2026-12-04, PR #5): all gangs and the hierarchy

| Feature | State |
| --- | --- |
| **13 factions** (Arasaka, Militech and NCPD included), a pyramid hierarchy with seat-gated climbing, a rank-coloured nameplate frame | Working |
| **Off-screen life every six game hours**: feuds, arrests, deaths, renown and merit | Working (hourly with smaller chances since Build 16) |
| **GANGS screen** first version, about 125 names per faction, chrome per rank; corporate hierarchies fixed | Working |

### Build 5 (2026-12-04, PR #4): the Tyger Claws loop

| Feature | State |
| --- | --- |
| **First nemesis loop**: a ganger V beats can survive, rank up, return with new chrome and hunt V | Working |
| **Nameplates** with name, rank and scars; a centred health bar | Working |

### Builds 2 to 4 (2026-12-04, PRs #2, #3): first play tests

| Feature | State |
| --- | --- |
| **Compile fixes** found by checking against the game's scripts; redscript pinned to 0.5.32 | Working |
| **No duplicate on respawn**; the mod log goes to CET's `gamelog.log`; dev keys moved off F5 and F9 | Working |

### Build 1 (2026-12-04, PR #1): skeleton

| Feature | State |
| --- | --- |
| **Phase 0**: repository skeleton, dev setup and three early experiments (spawn, persistence, nameplate) | Removed in Build 18 |

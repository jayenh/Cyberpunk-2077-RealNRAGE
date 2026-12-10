# Build 32 test plan: the data layer

One pass covers every step. The order matters only where a step says so. Branch `data-layer/build`, deployed to the
game folder. The previous install is in `_RealNRAGE_old\`.

**Before you start**

- Requirements: ArchiveXL, TweakXL, Codeware, RED4ext, redscript 0.5.32 and Cyber Engine Tweaks (for the keys and the log).
- Load a save **after** the prologue (fixers' contacts must be in the phone) and stand somewhere outdoors and quiet.
  Back the save up first.
- The mod's log is `bin\x64\plugins\cyber_engine_tweaks\gamelog.log`, written when the game closes. After the run,
  search it for the lines quoted below.
- In CONTACTS > Settings > Living City switches, **Street life** (17) and **Journal jobs** (18) must be ON (the default).
  **Turf** must be on for hideout litter.

**Dev keys bound for this test** (CET overlay > Bindings > RealNRAGE-dev; the old bindings file is
`bindings.json.bak-datalayer-build`)

| Key | Hotkey | Does |
| --- | --- | --- |
| Del | `rn_dev_street` | A street group of a local faction turns up near V |
| F8 | `rn_dev_surrender` | Everyone in that street group gives up where they stand |
| F6 | `rn_dev_fixer_job` | A fixer passes on a gang's bounty (phone thread plus journal) |
| F7 | `rn_dev_scene` | An aftermath scene 20 m ahead: killing, then arrest, then takeover, in turn |
| `/` | `rn_dev_crew` | The angriest waiting nemesis below rank 4 joins V's crew (needed for the hostage test) |
| PgUp | `rn_dev_hostage` | A crew member is taken hostage |
| Insert | `rn_dev_contract` | A private contract offer (already bound) |
| End | `rn_dev_headline` | A headline (already bound) |
| PgDn | `rn_dev_raid` | An NCPD raid (already bound) |
| `-` | `rn_dev_war` | The angriest faction goes to war (already bound) |

## 0. Start-up (step 1, 2, 6)

1. Load the save and wait 10 seconds.
2. **Look for:** no ArchiveXL or TweakXL error pop-up.
3. **In the log:**
   - `rules self-test: all passed`
   - `own records self-test: all passed`
   - `own records: N tactics copies, N boss copies` (both above 0)
   - `traffic tweak: N gang liveries copied`
   - `street life self-test passed`
   - `props self-test passed`
   - `journal jobs self-test passed`

## 1. Gang cars keep their colours (step 1)

1. With Gang vehicles ON, wait for gang traffic near V (or bind `rn_dev_drive` in the overlay for a drive test).
2. **Look for:** the gang's cars and bikes have the gang livery (Tyger Claws pink and black, Maelstrom red) while plain
   civilian cars stay plain.

## 2. Tougher survivors and bosses (step 1)

1. Beat a ganger, let them live, then wait for them to come back. A gun kill that they survived adapts them to guns.
2. **Look for:** a survivor adapted to guns comes with a shotgun; one adapted to blades or blunt hits comes with a rifle.
3. **In the log:** `tactics: NAME comes armed as RealNRAGE.Close...` or `...Range...`.
4. For bosses, bind `rn_boss_test` in the overlay and press it, or meet a head.
5. **Look for:** the boss bar shows the gang's own top title.
6. **In the log:** `boss: NAME fights as RealNRAGE.Boss...`.

## 3. Looks kept on promotion (step 3)

1. Note a named nemesis's face (GANGS screen or nameplate), then promote them: F6 is now the fixer job, so use
   `rn_promote` from the overlay if you bind it, or wait for a promotion in play.
2. **Look for:** when they next hunt V they have the same face and outfit as before.
3. **In the log:** `looks: NAME keeps ... after promotion`.
4. **Watch out:** `looks: ... is not in ...'s template, dropped` once is fine; every time means the look patch did not
   load.

## 4. Street life (step 4)

1. Press **Del**. A street group turns up nearby.
2. **Look for:** most of them smoke, drink, use a phone, squat, stand or lean on a bat. Nobody T-poses or floats.
3. **In the log:** `street life: rn_smoke__man_base__1` (or similar), one per member.
4. Walk up to them (within 15 m).
   - **Look for:** they leave the idle smoothly and turn to watch V.
5. Walk more than 20 m away.
   - **Look for:** they go back to an idle.
6. Walk up again and press **F8**.
   - **Look for:** they put their hands up, kneel or cower where they stand. The notice says how many gave up.
7. Hit one of them.
   - **Look for:** they drop the pose and fight or run.
   - **In the log:** `street life: ... ended, hostile`.
8. Fire a shot near a fresh group (press Del again).
   - **Look for:** everyone leaves the idle at once.
9. **Watch out:** `gave up on ... (anchor not loaded ...)` means the archive did not load. Check that
   `archive\pc\mod\RealNRAGE.archive` and `.archive.xl` are installed.

## 5. Scenes and litter (step 5)

1. Press **F7** three times, a few steps apart.
   - **Look for:** a killing scene with police holotape on three sides, crime-scene lights and a cigarette end; an
     arrest with tape; a takeover with bottles, cans and litter.
2. Walk 300 m away and come back.
   - **Look for:** the scenes are gone. Nothing is left behind.
3. With Turf on, walk near a gang-held hideout (pins on the WORLD screen; Kabuki and Japantown have several).
   - **Look for:** 3 to 5 bits of litter near it.
   - **In the log:** `props: N at the GANG hideout #ID`.
4. Walk away 150 m or more.
   - **Look for:** the litter goes.

## 6. Journal and fixer phone (step 6)

1. Press **F6**.
   - **Look for:** a phone notification. In the phone (Messages) the district's fixer has a **Street work** thread
     with an offer and two replies. No on-screen "Text from" pop-up appears for it.
   - **In the log:** `journal: FIXER offers #ID in slot N`.
2. Reply **yes**.
   - **Look for:**
     - the fixer answers;
     - the journal has a **Bounty** minor quest, tracked;
     - a quest-style pin (not the old bounty "!") is on the map and minimap;
     - no "holed up at ... Marked on your map" pop-up.
   - **In the log:** `journal: V took FIXER's job`, `journal: bounty job open for #ID`.
3. Go to the pin and take the target down.
   - **Look for:**
     - the quest completes with the game's own banner;
     - the fixer texts that the money is sent in the thread;
     - eddies arrive;
     - no "Paid N eddies" pop-up.
   - **In the log:** `journal: bounty job done`.
4. Press **F6** again and reply **no**.
   - **Look for:** the fixer answers and nothing is tracked.
   - **In the log:** `journal: V passed on FIXER's job`.
5. Save, load, and check the open job and pin are still there.
6. Track an ordinary lead in CONTACTS.
   - **Look for:** a **Lead** quest and a quest pin.
7. Press **Insert** for a contract and accept it.
   - **Look for:** a **Contract** quest when its target is tracked.
8. Hostages:
   1. Press **/** (a crew member), then **PgUp**.
      - **Look for:** a **Hostage** quest and a quest pin at the captor's hideout.
   2. Go there.
      - **Look for:** the hostage kneels until you reach them.
      - **In the log:** `street life: hostage freed`.
   3. Free them.
      - **Look for:** the quest completes, with no "You got NAME out" pop-up.
9. Turn **Journal jobs** OFF in settings and press F6.
   - **Look for:** the old pop-up text and the old pin.

## 6b. After the first test (re-test)

1. Track a lead (or take a fixer job) and go to the hideout.
   - **Look for:** the lead and their people are there.
   - **In the log:** `camp: NAME placed at hideout #ID`.
2. Take a fixer job while another lead is tracked.
   - **Look for:** only one RealNRAGE job quest in the journal.
3. Street groups (Del).
   - **Look for:** idles start and stay until a fight.
   - **In the log:** `street life: rn_...` per member; `ended (combat)` or `ended (hurt)` only once a fight starts.
4. CONTACTS > LEADS.
   - Select **Drop every lead you aren't tracking**, confirm: old leads go, the tracked one stays.
   - Select **Drop a lead**, then a lead, confirm: it goes; its journal quest and pin go if it was tracked.
5. Gang traffic (Gang vehicles ON), 10 minutes in gang turf.
   - **Look for:** gang cars and some gang bikes on the roads.
   - **In the log:** `vehicle: bike for 1 (gang traffic` or `gang traffic: no road out of sight`.
6. Ask a vendor about the news.
   - **Look for:** the choice has no price and no eddies are taken.
7. Fight a gang.
   - **In the log:** `heat: Gang a% -> b% (fear N respect N)` lines; no TweakXL `Ambiguous definition` errors.

## 6c. From the friend's play test

1. Kill a few ordinary gangers of one gang.
   - **In the log:** `heat: Gang a% -> b% (fear 1 respect 0)`, and `ordinary kill, capped this minute` after about four in a minute.
2. Track a lead, walk within 200 m of the hideout, untrack and track again.
   - **Look for:** the pin stays on the same hideout. Step out of sight of it and walk in: they are there.
   - **In the log:** `lead armed`, then `camp: NAME placed at hideout #ID`.
3. Gang traffic at heat stage 1.
   - **Look for:** they drive by and leave V alone.
   - **In the log:** `gang traffic: Gang riders leave V alone (heat stage 1)`.
4. Hold more than 8 leads.
   - **Look for:** a notice naming the lead that went cold.
5. If no hunt comes for a while.
   - **In the log:** `hunt: skipped because ...` says why.

## 6d. Play test 20:25 (camps and fixer jobs)

1. Take a fixer's job (reply yes) while close to the hideout, and walk straight there.
   - **Look for:** the target and their people are there; beating or killing the target completes the quest.
   - **In the log:** `camp: placing NAME (#ID, bounty) at hideout #ID, V N m off, REASON`, then `journal: bounty job done`.
2. Track a lead from further off and drive there.
   - **Look for:** nobody pops up in front of V; members stand apart, some in idles; they react when they notice V
     (the game's awareness indicator), not only when V fires.
   - **In the log:** `camp: NAME waits ...` lines while the spot is in view, then `camp: placing ...`; `street life:` lines.
3. Untrack and track again while their camp is out, then beat the lead.
   - **In the log:** `journal: lead job done`.
4. With a fixer's job open, let the target be dealt with elsewhere (hard to force: watch the log over a long session).
   - **Look for:** a text from the fixer that someone beat you to it, and the quest failed; or the quest done if you
     got them another way.
   - **In the log:** `job watch: bounty job on NAME failed (killed in a feud)` or `... done (...)`.
5. Notification key: Settings > Controls shows Open notification = T and Pocket radio = Z. Accept a fixer's job:
   T on the new-mission pop-up tracks it and Z no longer clashes.
6. Questioning on 5 (owner 22:00): look at a downed ganger. The panel at the bottom left says
   `[5] Interrogate     [Hold 5] Jack in` (no more "Ask"), and the hints on the right show 5. Tap 5: V asks. Hold 5
   (under half a second): V jacks in. C only crouches again. After a refusal the second line says "scare them more to interrogate again". The game's loot
   prompt shows at once next to it: F loots, 5 still interrogates (`Talk.HoldLoot: 0`; no `loot: withheld` in the log).
7. Fixer offer caps: take a fixer's job and keep downing gangers. No second offer comes while it is open; the log shows
   `jobs: offer skipped, a fixer job is still open`. After it is paid or failed, the next offer waits at least 90 game
   minutes (`too soon after the last offer`), the same fixer 3 game hours (`this fixer is resting`), and no more than 3
   come in a game day. Leave one offer unanswered for 4 game hours: `journal: <fixer>'s offer lapsed unanswered`, and
   the target stays in CONTACTS as a lead without the bounty. F6 still sends one at once and logs `caps ignored: ...`.
8. Gang traffic (play test 22:00): a gang car or bike that the mod sends (log `vehicle: bike for 1 (gang traffic, ...)`)
   now drives the game's own traffic lanes (log `... s, joining traffic`), with no off-road shortcuts. Hit it, or a rider,
   with a melee weapon: the riders turn on V at once (log `gang traffic: V hit the 6th Street bike (cause N), 1 rider(s)
   hostile`). Gang traffic now comes about every 1.5 to 2 minutes when it rolls (60% every 90 s) and may start 40 m away.
   Ramming: in your car, bump a gang car once (log `V's vehicle bumped the ... (1)`): nothing; bump it again within 15 s
   (`(2)`): its riders turn on V. Start-up log: `gang traffic self-test passed`.
9. Enemy cooling (owner 22:09): with a gang at some heat (say Maelstrom), kill several of its enemies (Tyger Claws) inside
   a minute. Maelstrom drops 1% for a named member or 0.5% for an ordinary one at Normal, and no more than 1% in that
   minute; the rest logs `heat: Maelstrom enemy cooling capped this minute (...)`.
10. Civilian bikes (owner 22:09): drive or walk around a city district for a few minutes. Start-up log: `civilian bikes
   self-test passed`; first roll: `civilian bikes: N civilian driver records, ...`. About every two minutes
   `civilian bikes: spawned at N m`, then `vehicle: driver is in after N s, joining traffic`: a plain bike with a civilian
   rider rides with the other traffic (lanes, lights, no shortcuts), never in gang colours. Shoot near it: the rider
   reacts like any civilian. Far away: `civilian bikes: removed`. Look for `the rider never got on` (a bad record).
11. Story gate (play test 22:21): track a story quest whose objective is far off or timed ("Balls to the Wall": meet
   Paco and Babs tomorrow evening). Log: `story gate: tracked <quest>, marker 2200 m` (or `unknown`) `... nothing held
   back`, and hunts, camps and civilian bikes carry on. Walk within 300 m of an active objective's marker: `V is on it`,
   and they wait. Start-up log: `story gate self-test passed` and `civilian bikes self-test passed` (no SELFTEST FAIL).
12. Fixer heat texts (owner 23:03): start-up log `heat texts self-test passed`. Push a gang's heat over a stage line
   (kill a few of its gangers, or `rn_dev_standing`). About 3 game minutes later the fixer who knows that gang texts:
   log `heat text: Wakako Okada on the Tyger Claws, stage 2 -> 3, line N`, and a `Text from Wakako Okada` pop-up that
   names the gang. The wording gets more urgent at purple and gold. Let it cool a stage (lay low): a calmer text. A
   second change for the same gang within a game hour waits; a change that ends where it started logs `no text`. Dev
   key `rn_dev_heat_text` (unbound; bind it in the CET overlay) sends one now for the angriest faction.
   Regina stands in for any fixer not yet in V's phone: the log says `(standing in for Padre)` and some of her
   lines say so ("not my usual crowd"). Several stand-in texts in a row never repeat one of her last 3 lines.
13. Laying low (owner 23:14): leave a gang with some heat alone for 12 game hours, then sleep or skip 12 hours more.
   Log: `heat: <gang> X% -> Y% (laying low)` lines only at stage changes, so check GANGS: at Normal it drops 1% every
   6 game hours on their turf and 2% elsewhere. Start-up log `Normal 500: ... 10% to 0 laying low in 30 game hours`.
14. Quiet gangs stop hunting (owner 23:16): with a nemesis waiting in some gang, leave that gang alone for 12 game hours
   (sleep). Log: `hunts: the <gang> have gone quiet ...`; no hunt from them after that (if nobody else is due, the
   `hunt: skipped because` line counts them as `in gangs V has left alone`). Hurt one of theirs (a street ganger is
   enough, if seen): `hunts: V hurt the <gang> again`, and their hunts can come again.
15. Hunt fights keep the timer (owner 23:24): when a hunter and backup come for V, kill or down them. Log: their
   `heat:` lines end `(hunt fight, timer kept)`, and 12 game hours after V's last own fight that gang still goes
   quiet. Fight a street group or go to a tracked camp instead: no `timer kept`, and the 12 hours start again.

## 7. Languages and line tidy-up (step 7)

1. Switch the game's text language to another language (for example Deutsch) and open the phone thread and journal
   quest.
   - **Look for:** the English lines, not bare keys like `rn_regina_offer_1`.
2. Talk to vendors a few times.
   - **Look for:** no odd spacing in their lines.

## What to send back

- `gamelog.log` and `r6\logs\redscript_rCURRENT.log`.
- Per section: works, or what you saw instead (a screenshot helps for poses and props).

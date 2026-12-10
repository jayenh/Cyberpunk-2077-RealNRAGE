# Phase 3: a city that moves without V

Built 2026-12-05 on branch `phase-2/full` (stacked on the Phase 2 fixes). Compiled against the game's scripts with
`tools/lint.sh` (redscript 0.5.32 + Codeware 1.21.6); **not yet run in the game**.

Scope from the plan: off-screen sim (wars, turf, hideouts changing hands, betrayal, revenge plots); minds, memories,
ties, romance, rumours, news feed. Gate: performance and save size within budget on a long save.

## Systems

| System | How it works | Where |
| --- | --- | --- |
| Hideouts | Learned, not hand-placed: when the game spawns a faction's ganger, that spot becomes one of the faction's hideouts, unless one is within 150 m. Not while a save is still loading (no district yet). A lead's hideout is never within 200 m of V when it is picked; CONTACTS gives its distance and compass direction from V (`Core/Where.reds`). Up to 10 per founding faction, 130 in all. Each remembers its district and who holds it now. | `Core/Turf.reds` (`RNTurfSystem.Learn`), `Director.OnNpcAttached` |
| Leads at hideouts (owner, 00:16) | A lead holes up at a hideout of their faction: the interrogation's district first, at least 200 m from V. If the faction has no known hideout, the spot where V questioned their ganger becomes one. Tracking pins the hideout on the map (only once the heat stage lets them out). Within 220 m of it, the lead and their people are placed there, not expecting V; beyond 380 m they are taken out again and stay there. Sightings no longer spawn anyone: they give V a lead and its hideout, tracked at once if nothing else is. | `Director.AssignHideout`, `UpdateLeadPin`, `StartCamp`, `Sighting` |
| V clears a hideout | Beat or kill the lead at their hideout: the hideout lies empty for 48 game hours (fear and respect as for a kill), then its founder moves back in, or 40% of the time an enemy at war gets there first. | `Director.ClearHideout`, `RNWorldSim.Resettle` |
| Relations and wars | One value per pair of the 13 factions (78 pairs), -100..100. Start: usual rivals -45, corps/NCPD against the street -20, others -10. Every street fight sours the pair (-8, a kill -15); old rivals flare up (6% a turn, -15); otherwise relations drift back 1 a turn. War at -70 or below, peace once back above -40; a war cools by only 1 a turn. War and peace are on-screen messages and in the feed. | `RNTurfRules`, `RNWorldSim.Relations` |
| Raids | Each turn, each war has a 35% chance of a raid on one of the defender's hideouts (one in a district the attacker also holds, if any). Odds 15..75% by strength (living members weighted by rank). A faction never loses its last hideout. Leads who held a lost hideout must find another. | `RNWorldSim.Raids` |
| Wars change feuds | A faction at war fights twice as often and 70% of the time picks its enemy; otherwise a member's vendetta, otherwise a usual rival. | `Director.FactionTurn`, `RNWorldSim.FeudTarget` |
| Minds | Temper, loyalty and ambition, 0..100 each, worked out from the member's id, so they cost nothing in the save. Shown in the dossier (e.g. "HOT-HEADED, DISLOYAL, AMBITIOUS"). Temper picks raid leaders; loyalty and ambition drive betrayal and defection. | `RNMind` in `Core/Records.reds` |
| Ties | A few members a turn settle one tie in their own faction: kin 15%, friend 20%, rival 15%, none 50%. | `RNWorldSim.FormTies` |
| Revenge | When someone dies, their kin or friend swears revenge: on V (hate 45 for kin, 30 for a friend; a new nemesis who comes within 6 h) or on the faction that killed them (a vendetta: relations -10 and feuds aimed at them). A rival is not sorry (renown +1). | `RNWorldSim.OnDeath` |
| Betrayal | Rarely, the most ambitious, least loyal member turns on someone in the rank above (their rival if they have one) and takes the seat. A head keeps their 25% survival chance; if it holds, the traitor dies. | `RNWorldSim.Betrayal` |
| Defection | In a war, a disloyal member (rank 3 or below, no quarrel with V, not a lead) goes over to the enemy, starting at the bottom. Their name never changes. | `RNWorldSim.Defections` |
| Rumours | When V frightens a faction, every other faction in the same district hears a quarter of it (city-wide fear). | `RNStreetSystem.Shift` |
| Memories | The dossier shows the last three things that happened to a member (REMEMBERS), from the feed. | `GangPage.MindLines` |
| News | New feed kinds: WAR, PEACE, TURF TAKEN, V CLEARED, BETRAYAL, TURNCOAT, REVENGE, MOVED IN. The feed now keeps the latest 150 entries. | `UI/WorldPage.reds` |
| Screens | GANGS summary: WARS AND TURF (enemies or the worst blood, hideouts and districts). Dossier: traits, tie, vendetta, former faction, REMEMBERS, and where a lead holes up. WORLD standings: "at war". CONTACTS: where each lead holes up. | `UI/` |

## Budget (the Phase 3 gate)

Everything new in the save is capped:

| Saved | Cap | Rough size |
| --- | --- | --- |
| Hideouts | 130 | 9 fields each |
| Relations | 78 (every pair once) | 5 fields each |
| Feed events | 150 (was 60) | 8 fields each |
| New per-member fields | hideout, tie, tie kind, vendetta | 4 small fields |
| Minds | 0: worked out from the id | nothing |

Living members stay at 13 x 19. Dead members are pruned once nothing in the feed mentions them and they hold no grudge.
Work per world turn (every 6 game hours) is a few passes over about 300 records and 130 hideouts. Per ganger the game
spawns, one pass over the hideouts, once per ganger. On load, the log reports records, hideouts, relations and wars
(`turf: ...`): check those on a long save.

## Decisions (the owner's rule: weigh, recommend, act, list them here)

1. **Hideouts come from where the game puts its gangers.** Hand-placing coordinates for 13 factions would mean
   guessing positions we can't check from here. Learning them puts every hideout on real, walkable gang turf and
   grows with play. The cost is that a faction V hasn't run into yet has no known hideouts; its leads say "hideout
   unknown" until one turns up, and the first interrogation always gives one.
2. **Sightings give a lead instead of spawning someone.** The owner's 00:16 note was about spawning on V; a sighting now
   names the hideout and, if V isn't tracking anyone, tracks it.
3. **Grudge-holders still come to V.** Hunters are the nemesis system's core; only leads and sightings moved to
   hideouts.
4. **Wars come from the feuds.** Wars are not scripted or random: every fight, flare-up and vendetta moves the pair's
   relations, and war breaks out at -70. The rates are set so a war starts within a few in-game days. The dev key `-`
   starts one now.
5. **Minds cost nothing in the save.** Traits are worked out from the member's id. They are fixed, which suits named
   characters.
6. **Ties stay inside a faction.** That keeps revenge readable: kin avenge kin, and a vendetta turns a faction on its
   rival.
7. **Rumours are fear only, by district.** Respect does not travel; fear does. There are no feed entries for rumours,
   which would flood it.
8. **Romance moves to Phase 4.** It needs conversation and a reworked "people V knows" (owner asked at 00:08 for an
   informant rework), so it belongs with that work, not bolted onto vendors now.
9. **A raid never takes a faction's last hideout**, so no faction is wiped off the map.
10. **V clearing a hideout counts as a kill** for fear and respect, and the place stays empty for two game days.

## Not checked in the game yet

- `MappinSystem.RegisterMappin` with a position (a pin with no object behind it) on the map and minimap. The first try used `Mappins.QuestDynamicMappinDefinition` and drew nothing (play test 12:29); now `Mappins.DefaultStaticMappin`, tinted cyan by `Hooks/LeadPinColorHook.reds`.
- Leads placed at a hideout far from where V questioned them: navmesh snapping within 10 m of the learned spot.
- How many hideouts a normal session learns, and whether 150 m spacing feels right.
- Whether wars start at a good pace (dev key `\` runs a turn; `-` forces one).
- Stories: whether `hitFlag.Headshot` and the dominating damage type read right for every weapon; whether
  `BaseStatusEffect.Cloaked` plus the Fear state looks like a getaway on a spawned NPC.

## Full heat: consequences and ways down (owner, 04:23 to 04:29)

The owner asked what a full heat meter should cost V and how V can bring it down. They took every idea except changing V's
face ("the player should not feel forced to change their appearance"). Rules in `Core/Heat.reds` (`RNHeatRules`,
self-tested); the rest is in `Nemesis/Director.reds`, `Core/Street.reds` and `Hooks/VendorPriceHook.reds`.

**The contract.** At 90 percent heat a faction puts a contract on V (a message from the faction, CONTRACT in the feed,
"CONTRACT ON V" in GANGS and WORLD). It holds until the heat falls below 70.

| While a contract holds | How |
| --- | --- |
| Hit squads | Every hunt by that faction brings a second ranked member and its specialists: a netrunner hanging back (Maelstrom, Voodoo Boys, Scavengers, Barghest), Arasaka's ninjas and netrunner, NCPD's MaxTac, Militech's heavy response unit. Factions with no specialist in the game send an extra elite member. |
| Their turf attacks on sight | Their gangers spawned in a district where they hold a hideout turn hostile to V. Quest characters are never touched. |
| The street sells V out | People V knows are too scared to warn V. Each world turn (30%) the least friendly person V knows on their turf talks: the angriest hunter comes now, and an informant stops being one. |
| Vendors charge more | On their turf, every vendor's prices are 25% higher (the vendor's own price multiplier, so the shop screen and the eddies taken agree). |
| Bounty hunters | Each world turn (25%) a ranked member of another faction not at war with them goes after the money: a new grudge (20) and a message. |
| Crew jumped | Each world turn (20%) they jump one of V's crew and hold them at a hideout for 12 game hours. The place is pinned; going there starts a fight with the captor and their people, with the hostage beside them; down the captor and the hostage is free. Or pay a ransom (1,500 + 500 x rank) in CONTACTS. Out of time: the crew member dies. |

| Ways down | How |
| --- | --- |
| Lay low | Each world turn with no harm done to them for 12 game hours, heat drains 2, or 4 if V is away from their turf. |
| Sit-down through a fixer | Tribute, renamed. Costs the old tribute plus 60 x heat. A day's truce, grudges cool, and the heat drops to the start of the stage below. |
| Work for them | Every member of an enemy at war that V downs cools them (fear -3, -4 for a kill; respect +2, +3). Every third job they text V a lead on that enemy. |
| Give someone up | A lead (never a head) handed to his faction's enemy at war, or its worst rival: they cool 15 and respect V 10 more; his own faction's fear rises 10; half the time he is killed for it, otherwise he blames them. V loses the lead. |
| Hand a defector over (owner, 12:23) | V betrays a crew member to the faction they left: that faction cools 25 and respects V 15 more. They live, back at the bottom, and hate V completely (100); they come for V a day later. |

The limits the owner agreed: anyone with a grudge still hunts V whatever the heat, and a head still needs a lead.

### Decisions

1. **Contract at 90, lifted below 70**, so it doesn't flicker on and off at the edge.
2. **Specialists are only the game's own records** for that faction (a Maelstrom netrunner for the Maelstrom). Mixing
   another faction's netrunner in could make the squad fight itself. Militech gets its heavy response unit rather than
   drones: no drone record is confirmed for this build.
3. **Hostile on sight only on their own turf** (districts where they hold a hideout), never quest characters, so
   missions in those districts are not broken.
4. **One hostage at a time**, and only while a contract holds; 12 game hours to act.
5. **Sell-outs come from the least friendly person V knows there**, and an informant who sells V out is no longer one.
6. **Bounty hunters never come from a faction at war with the one paying.**
7. **Giving up a head is not allowed**: a head still needs V's own lead (owner, 22:40).
8. **All the new CONTACTS actions ask to confirm**, like payments; the box says PAY for payments and DO IT otherwise.

## Stories: survival, comebacks and legacy (owner, 04:52 to 05:01)

After Shadow of Mordor: fewer, more memorable enemies whose history with V carries on. Code: `Core/Records.reds`
(RNStory, RNCause, RNStoryRules), `Core/Epithets.reds` (generated), `Hooks/HitHook.reds` (how V hurt them),
`Nemesis/Director.reds` (stories section), `UI/Story.reds`, GANGS dossier and WORLD > FALLEN.

| System | How it works |
| --- | --- |
| How V hurt them | Every hit V lands records a cause: gun, blade, blunt, fire, shock, toxin, quickhack, explosion, headshot. Damage over time doesn't overwrite it. A lethal takedown, a headshot or an explosion leaves no doubt. |
| Unconfirmed kills | Any other kill: no message (owner, 12:17: don't guide the player). They are presumed dead: off the ladder, but their seat is held (VACANT) and nobody steps up, swears revenge or inherits yet. V makes sure by being within 3.5 m of the body for 2 s out of combat (looting counts); the 45 s only run out of combat, capped at 4 minutes. Leaving (60 m) or waiting it out rolls the survival chance. A save/load mid-check rolls on the next tick. |
| Survival odds | Plain ganger 10%. Named: 40% + 5% per rank - 10% per earlier survival, 10..65%. Heads never below 25%, and even a "certain" kill on a head is unconfirmed. |
| Hidden survival | Nothing on screen. The card says PRESUMED DEAD either way. He gets chrome against the cause (resistances +35, or +15% health for guns and headshots), and maybe a title: 60% on the first survival, certain after. |
| Titles | 355 original titles, 35 per cause plus 40 general ones, append-only. Never one anyone alive holds, preferably one nobody in the save has had, else one nobody in his faction had. Shown as "Name, the Scorched" once he's back. |
| Comebacks | When he hunts again: "X is alive: \"You burned me in Kabuki. Your turn.\"" The whole story is revealed, he retakes his rank (the least-hating holder moves down) and climbs if a seat above is open. |
| Vacancies (owner, 05:39) | No instant reshuffles. A confirmed death (or any off-screen loss) leaves the seat VACANT for 12 game hours; then the ladder moves up and, for someone V killed, kin joins at the bottom as heir. A presumed death holds the seat 24 h; a survivor's seat is never filled (every survivor is back within 18 h: hunting, or off-screen at return time + 6 h). If they really died, the gang buries them at 24 h (WORLD: BURIED), friends swear revenge, the ladder moves up and an heir is named. |
| Taking the seat back | A survivor who comes hunting climbs if a seat above is open; otherwise the holder at their rank with the least hate for V moves down a rank (the ranks below sort themselves out). A head can't hunt without a lead, so a surviving head turns up off-screen once their return time is up and takes the gang back (message, WORLD: ALIVE). |
| Escapes | Below 25% health, once a fight: cloaks, panics, gone after 4 s unless V finishes him. 45% for cold tempers, 10% for hot-heads, 25% otherwise, 20% for heads. +10 hate. |
| Heirs (owner, 05:41) | Once a seat V emptied is settled, the ladder moves up as usual and the dead one's kin joins the gang at the bottom (rank 1) as their heir: chrome against whatever killed them from the start (same adaptation as a survivor), hate 20 + a quarter of the dead one's, back for V in about 12 game hours. No jumping into the seat, no inherited body. |
| Off-screen protection | Someone with history with V dies in a feud 10% of the time instead of 40%. Arrests and off-screen deaths take only strangers. |
| Cap and reasons | At most 8 nemeses hunting. Nobody hunts V without history or a reason (revenge, bounty, contract, heir). |
| History | GANGS dossier: HISTORY WITH V, newest 6 revealed lines, HEIR TO X. WORLD > FALLEN: V's dead or presumed-dead enemies with their last 4 lines. Feed: LEFT FOR DEAD, HEIR, GOT AWAY; KILLED BY V says when V made sure. |

### Decisions

1. **Order built:** odds and data first, then cause tracking and unconfirmed kills (everything else hangs off them),
   then survivals, comebacks, escapes, heirs, protection, and the screens last.
2. **The roll happens after the body check, not at the kill**, so walking up to the body really decides it.
3. **Superseded at 05:39 (owner):** seats now stay vacant (12 h after a confirmed death, 24 h after a presumed one),
   and heirs and revenge only come once the death is settled, so nothing is filled or inherited while the holder is
   alive. Survivors who can't hunt in time turn up off-screen 6 h after their return time, before the 24 h are up.
4. **Survivors V never knew (plain gangers) stay invisible** until they turn up, so nothing hints at the survival.
5. **Titles are kept secret while presumed dead**, and only the first title sticks (later survivals add a line, not
   a new name).
6. **Guns and headshots adapt with health (+15%)**: the game applies no resistance to ranged hits, so a resistance
   would do nothing.
7. **A head's "certain" kill is still unconfirmed** (owner, 22:31: heads always have a chance).
8. **Escapes cloak and despawn** rather than pathing away: the game has no reliable flee-to-point for spawned NPCs.
9. **The fallen with a story are never pruned** from the save (they're small and the FALLEN tab needs them).
10. **Dev key `rn_dev_lucky` is on Pause** (owner 11:41 freed Del, PgUp, PgDn, End, Insert and Pause for dev keys; Home stays the CET overlay).

## Intel from downed gangers (owner, 12:23)

Look at a ganger who is down but alive (knocked out, not dead), within 2.5 m, out of combat and on foot: the game's own
game's control hints on the right show **[5] Interrogate** and **[Hold 5] Jack in** (owner 22:00; it was F, then C) (after a refusal only Jack in is offered, the owner 14:36) (`Nemesis/Downed.reds`; the owner
12:59). A first try in the choice widget on R fought the game's [R] Pick Up Body prompt and flickered. F does nothing
else on a body, and it is the grab key elsewhere.

| Choice | What happens |
| --- | --- |
| Question | The usual chance to talk (rank and the faction's fear), 10 points lower: they're dazed and defiant. They give the next rung up, as when grabbed. |
| Jack in | Always gives the next rung up (the head is still only revealed 4% of the time, the owner 22:40). Twice the faction fear. Then a synapse burnout roll: 25% + 5% per rank (max 50%) kills them, a certain kill. |

Each ganger can be asked once, whichever way. The head rule still applies to jack-ins.

## Talking to vendors (owner, 12:35)

**Ask about the news** and **Buy information** join the vendor's own choices (picked with F, like Trade; the owner 12:47):
`Hooks/TalkChoicesHook.reds` adds them when the game fills the vendor's talk layer (`GenericTalk` / `ReturnTalk`),
`Hooks/TalkChoiceHook.reds` hears the pick, and `Hooks/TalkLayerHook.reds` logs every layer a vendor raises. A vendor
whose talk layer never comes up (one who talks through a scene conversation, like Claire) gets two control hints
on the right instead: **[R]** news, **[Hold R]** information (13:10: in the choice box the game's F never reached them)
(`Nemesis/Talk.reds`). V's question and the vendor's answer show as a subtitle line ("NAME: line") that the mod draws
on the HUD layer (Codeware's `inkSystem`): lines pushed into the game's own subtitle widget through
`UIGameData.ShowDialogLine` never appeared (play test 13:22). The lines (426 of them, 22 situations) are generated from `tools/gen/dialogue.py`; a line
doesn't come back until two thirds of its pool has been used.

| | |
| --- | --- |
| News | Free (was 100 eddies; the owner 2026-12-07: it gives no lead). One thing V hasn't heard yet: who is hunting V, a contract on V, how the local gang feels about V, or the last 72 game hours of the world (V's kills, feud kills, step-ups, arrests, wars, hideouts changing hands, betrayals, defections). News about the gangs around here comes up 70% of the time when there is some. Nothing new: free. |
| Information | A lead (rank 2 to 4, never the head) on the hottest gang around here if they have one, else on the gang that hates V most. 750 eddies, 600 from an informant; one per vendor per game day. The lead is exposed and gets a hideout; track it in CONTACTS. Nothing to sell: free. |
| Refusal | 5% + 12% per heat stage of the hottest gang here, +25% if that gang has a contract on V, minus like/4, fear/5, and 15% for an informant (0 to 90%). A vendor who refused stays shut for 2 game hours. Nothing is paid. |

Decisions:
1. **The vendor's own choice list first** (owner 12:47); the tap/hold R fallback matches questioning a downed ganger.
2. **Leads moved out of CONTACTS**: informants are bought from face to face now; CONTACTS still lists them.
3. **Never a word about someone V thinks is dead** (hidden survivals stay hidden), and no news from before 72 h.
4. **Our choices are added beside the game's own** in the widget (also for the downed prompt now), never replacing them.
5. **Talking counts as a visit**, so vendors V talks to get to know V and can become informants.
6. **Tried and dropped (2026-12-07): our own group in the vendor's choice box.** A throwaway test put **Ask about the news**
   and **Buy information** as a separate group (titled with the vendor's role) under the vendor's own line ("Could use a
   drink"). In game it showed, but it did not work: it sat beside the vendor's own choice with its own F, and could not
   be used (owner 22:39). The test was removed and never committed; vendors stay on the behaviour above. Revisit later.

Checked in the game: `Character_Record.VendorID()` finds vendors in the world, and the [R] fallback works at the
Afterlife (13:18: news bought, charged). Not checked yet: which layers ordinary vendors raise (`talk: vendor ... layer`
in the log), our choices sitting beside a vendor's own, and the mod's own subtitle line.

## Play test fixes (2026-12-05)

From the play tests between 12:17 and 13:26.

| Found | Fix |
| --- | --- |
| The "is down / make sure" message guided the player | Removed: V only sees them drop (owner: never guide the player) |
| The downed-ganger prompt on R flickered against the game's [R] Pick Up Body | **[5] Interrogate / [Hold 5] Jack in** (was F, then C) in the game's control hints on the right |
| R and F prompts did nothing | The game sends no press event for these actions: a tap acts on release, a hold on the game's own hold-complete event (0.3 s) |
| Vendor choices inside a scene conversation (Claire) couldn't be picked and vanished on scroll | Such vendors show **[R]** news / **[Hold R]** information in the control hints instead |
| Vendor talk had no visible lines | The mod draws its own subtitle line on the HUD |
| Hand-over and payment confirm boxes were see-through | Solid dark panel under the confirm box |
| A click on a lead toggled it twice (on and off) | Rows act on a click only, and only on the row the press began on; a tracked lead is cyan and marked TRACKING |
| The lead pin wasn't on the map | Static mappin for a fixed spot; drawn cyan (the game's gig "!" icon) on the map, minimap and in the world, so it can't be mistaken for a gig |
| A lead tracked while V stood near their only hideout appeared around V at once | They are placed at the hideout only once V has been more than 250 m away since it was pinned and comes to it |
| GANGS and WORLD buttons showed over the MAP | They are hidden whenever the hub opens one of its menus |
| A tracked lead whose rank the heat didn't let out yet had no pin at all, and a lead bought from a vendor could have nowhere to be pinned (no hideout of that faction known yet) | The pin shows as soon as V tracks them (they are only there once the heat lets them out); a lead with no known hideout gets one a few hundred metres from V (whoever sold it knows the place) |
| The vendor's subtitle line ran into the choice list and showed the shop's name | Centred at the bottom under the choices, with the person's own name |

Decisions:
1. **No mission objective or automatic route.** The game has no script call to set a route to a map pin; the player
   selects the cyan pin on the map and uses Track Waypoint, like any map pin. A scripted quest objective would need an
   invisible entity at the hideout; kept for later.
2. **Cyan for the tracked lead everywhere**: the CONTACTS row, the map, the minimap.
3. **Our own subtitle line** rather than more attempts at the game's subtitle system: it shows whatever the game's
   subtitle settings are.

## Heat decides who is about (owner, 13:59)

The heat stages are the rank colours: grey 1, green 2, blue 3, purple 4, gold 5.

| Rule | How |
| --- | --- |
| Street groups | Each director tick (10 s) on foot, out of combat, with nothing else going on: 12% that 2-3 of a local faction's gangers turn up 45-80 m away with one (sometimes two) named members, at the heat colour 65% of the time, else a lower one. Never the head, nobody with a grudge (they hunt instead), nobody tracked. They stand talking in a loose circle or two knots facing each other, in a random order, with different records and looks (`Core/Looks.reds` picks an appearance from the record's own family). Inside 15 m they turn to watch V and turn back once V is past 20 m; They are hostile to V in the game's sense but unaware, so the game's own detection and its awareness indicator decide when they notice (owner 16:23: they turned on V at once with our own timer). Our timer is gone (`RNStreetRules.StreetAnger` stays in the rules unused). They go when V is 250 m away; the next group comes after half a game hour (`Nemesis/Director.reds`, `SpawnStreetGroup`). |
| Questioning | Rank r (a plain ganger is 1) can only name rank r+1, and only if the faction's heat stage is at least r (`RNStreetRules.MayRevealAbove`). Otherwise "talks, but has nothing on anyone above them". The talk chance and the head's 4% stay. Jack-in still always talks, under the same cap. |
| Tracking | Anyone revealed can be tracked: pinned at once and at their hideout whatever the heat. |
| Heat for revealed members | First hit 2 + rank, beating them 6 + 3 x rank, killing them 10 + 5 x rank, on top of the usual. |
| Vendor and informant leads | Rank at most one above the heat colour, never the head (`RNStreetRules.LeadRankCap`). |

Decisions:
1. **Sightings are gone.** "Word on the street" revealed a member with no work from V, a shortcut.
2. **No head on the street at any heat**; heads are met only at their hideout once a purple names them.
3. **Jack-in keeps its certainty** but obeys the heat cap, so it is no shortcut either.
4. **Grudges still hunt whatever the heat** (owner, 22:44).
5. **Dev key Del** (`rn_dev_street`) brings a group now, for testing.

## Fear and intimidation (owner 14:01, 15:43, 16:04)

> **To rework later (owner 20:44, 2026-12-07):** the whole questioning system on downed gangers (fear panel,
> Interrogate / Jack in / Recruit, their keys and odds) is to be reworked later in the project. Keys today: [5]
> Interrogate, [Hold 5] Jack in (the game's Keyboard_5 action: keyboard only, no controller button; the owner 22:00), [1] Recruit.

Looking at a downed ganger in reach shows a panel at the bottom left (`Nemesis/Fear.reds`, rules in `Core/Fear.reds`):
the ganger's name, a fear meter (0 to 100) and one word for how likely they are to talk. The chance is shown as words,
not a number: **HOLDING OUT** (chance under 35%), **WAVERING** (35 to 64%), **BREAKING** (65% or more), and
**WON'T TALK** (shown only after one of the few who never talk has refused).

Everyone takes it differently (owner 16:04). Each person has a profile made from their own seed (a named member's id,
a plain ganger's entity hash), the same every time V meets them (`RNFearProfile`, nothing saved):

| Part | Rule |
| --- | --- |
| Starting fear | A third of the faction's fear of V in that district, +10 if V has beaten them before, never above 40. Remembered for the ones V has just left (not saved). |
| How they take each threat | A factor from 0.3 to 1.7 each for aiming, hits and chrome. Every time it also gets a fresh random amount. |
| What each can ever add | Aiming at most 8 to 33, hits 6 to 31, chrome 4 to 19, per person. Pointing a gun and waiting only gets so far. |
| Resistance | 10 per rank, up to 25 for their own loyalty, up to 20 for how much they hate V, +20 for a deep grudge (hate 60 or more), -10 if V once spared them. |
| Chance | fear - resistance + 30, between 5% and 95%. |
| Never talk | 8% of plain gangers and 4% more per rank can't be broken: the chance is always 0. Only Hold 5 (jack in) works on them. |
| Threats | Aiming a weapon at them (about 2.5 a second on average), a cyberarm out (Mantis Blades, Gorilla Arms, Nanowires, Projectile Launcher: about 1.8 a second), each hit (4 to 14). Fear cools 0.6 a second toward where it started. |
| [5] Interrogate | One roll at the chance shown. A refusal costs 10 fear and shuts the ask until fear has risen 12 above where it was; [Hold 5] Jack in is always there. |
| [Hold 5] Jack in | Unchanged: always talks, the burnout risk applies. |
| Breaking | A captive in the BREAKING band who talks also gives one extra: their eddies (100 a rank + 0-99), the place the faction keeps its cash (350 a rank + up to 297, paid at once), or the number of guards at the lead's hideout (the camp really has that many). |

Not built yet: a spoken threat key, shots fired near them, a non-lethal quickhack, surrender, and the reaction of nearby
gangers. The threat key clashes with the game's own [R] Pick Up Body on a body.

### Jack-in burnout (owner 16:08)

A failed jack-in applies the quickhack's own effect (`BaseStatusEffect.BrainMeltLevel2/3/4` by rank, the game's Brain Melt, shown as Synapse Burnout), so the head burns and they drop with the game's burnout animation. If they are still alive 4 seconds later they are killed anyway (`RNBurnoutFinish`). The log says "jack-in burnout: effect applied" or "refused".

A burnout is no longer a sure kill (owner 16:10). It counts as an unconfirmed kill that takes the survival roll straight
away (V is standing there, so there is no body check to walk away from), with the usual odds for their rank and scars.
A survivor comes back adapted twice: to how they were down before the jack-in (the last way V hurt them, a knockout
counts as blunt) and to the burnout itself (`RNCause.Burnout`, "shielded synapses": quickhack and shock resistance).
Their dossier line reads, for example, "Came back with shielded synapses and a reinforced skeleton."

### Fear fixes (owner 16:20)

| Problem | Fix |
| --- | --- |
| Gun shots did nothing | Every shot V fires while looking at the captive counts like a hit (4 to 14 times how they take hits, same cap). Counted from the player's right-hand weapon state going to Shoot. |
| A melee hit killed them | A melee blow (Melee, QuickMelee, StrongMelee, Direct) on the captive the panel is on is flagged `DealNoDamage` (`Hooks/HitHook.reds`): it frightens, it doesn't hurt. Shots still can kill. |
| F is also the loot key (moved to C at 21:00, then 5 at 22:00) | Chosen by the owner: the panel and F / Hold F only appear for a body with nothing left to loot (`ScriptedPuppet.IsContainer()` false). V loots first, then asks. |


### Heat pace and loot hold (owner 16:24-16:26)
- Heat builds at half speed: `RNStreetSystem.Shift` halves fear gained and respect lost (rounded up, so a small gain still counts). Lay-low cooling is halved too (`RNHeatRules.CoolPerTurn` 1 on their turf, 2 elsewhere). Positive respect is untouched.
- Loot hold: `Hooks/LootHoldHook.reds` clears the game's loot choices ("Loot" and the "QualityRange_*" layers) on a downed nemesis-faction ganger until V has talked, jacked in or been refused (`NemesisDirector.WithholdLoot`). The fear panel and F / Hold F now show regardless of loot. Unverified in game: whether the loot prompt reappears at once after the interaction. Delete the hook file to undo. Off by default since questioning moved to C (owner 21:02): the loot prompt shows at once, F loots and C interrogates; `Talk.HoldLoot: 1` in rules.yaml brings the hold back.

### Heat speed scale (owner 21:04 on 2026-12-06, checked 19:50 on 2026-12-07)
The bar is a fixed 1000 units (0.1% each). Every gain and every cooling step is in points of the old 1-100 bar (after
the halving above) and is multiplied once by `RNHeatRules.UnitsPerPoint` = 1000 / bar size: fast 100 = 10 units
(1% a point, the old system), normal 500 = 2 units (0.2%, 5x slower), slow 1000 = 1 unit (0.1%, 10x slower). Stage
cut-offs (10, 25, 45, 70%) and the contract (90%, ends below 70%) are shares of the bar, not scaled again, so they
take 5x / 10x as many points at normal / slow. A sit-down drops a stage at every speed.
Cooling has its own softer scale (`RNHeatRules.CoolUnits`, rules `Heat.CoolFast` 10 / `CoolNormal` 5 / `CoolSlow` 3
units per point): 1x / 2x / about 3.3x slower than the old system, so heat is slow to build but never takes all day to
shed. It covers every way down (`RNStreetSystem.Cool`: laying low, work for them, giving someone up, sending a
defector home). Laying low: per 6-game-hour turn after 12 quiet game hours, 2 points on their turf, 4 elsewhere
(doubled from 1 / 2, the owner 2026-12-07 23:14; `Heat.LayLowOnTurf` / `LayLowOffTurf`): fast 2% / 4%, normal 1% / 2%,
slow 0.6% / 1.2% a turn. Gold (70%) to grey at normal: about 15 game days on their turf, 7.5 elsewhere. Sleeping and
skipped time count: the world tick catches up missed hours, up to 24 a tick.
Quiet gangs (owner 23:16): once those 12 game hours have passed, the gang sends no new hunts until V hurts one of theirs
again (`RNHeatRules.IsQuiet`, `Hunt.QuietAfterLayLow`); a hunt under way plays out, grudges are kept. Hunt fights
(owner 23:24): harm to what the gang sent (the hunt's people and their bodies, unless it was a camp or rescue V went
to; gang traffic hostile on sight when V first hit it) adds heat but leaves `lastHurt` alone, logged `(hunt fight,
timer kept)` (`RNHeatRules.GangsMove`, `Heat.HuntFightsKeepTimer`). Harm nobody saw adds nothing and wakes nobody.
Fixer heat texts (owner 23:03): a stage change, up or down, settles 3 game minutes, then the fixer who knows the gang
(`RNFixer.Home`; Regina stands in for fixers V hasn't met) texts V from `tools/gen/dialogue.py` pools `HeatUp1-4` /
`HeatDown0-3` per fixer (3 lines each, Regina 8 plus 3 stand-in lines), one per gang per game hour, never one of the
fixer's last 3 lines for that change (`RNHeatTextRules`, `Heat.FixerTexts`).
`RNHeatRules.SelfTest` checks the 1x / 5x / 10x gain ratios and that cooling is never slower than gains; the start-up
log prints one line per speed with both.

### Lead pin GPS (owner 16:30)
The lead pin uses `BountyHuntVariant`, so its map tooltip reads "GUN FOR HIRE: Neutralize the target" (that IS our pin). `Hooks/LeadPinTrackHook.reds` tracks it as the player's waypoint (GPS + minimap) as soon as it is selected on the map.

### Jack-in is a gamble (owner 16:41)
Burnout rolls first (25%+5%/rank, max 50): a burnout gives NO intel. Otherwise intel comes with 55%-8%/rank (min 15%: rank 0 55, 1 47, 2 39, 3 31, 4 23, 5 15; was 80%-10% until the owner 17:23: too easy), else "finds nothing useful" (feed event NoTalk detail 4). `RNIntelMode.JackInIntelPercent`.

### Lead pin tooltip (owner 16:42)
`Hooks/LeadPinTooltipHook.reds` wraps `WorldMapTooltipController.SetData`: the lead pin's tooltip reads "Lead: <name>" with "<rank> of the <faction>. Hideout." (replaces "Gun for hire").

### Phase 6 idea: jack-in and the Netrunner skill (owner 17:23; moved to Phase 6 on 2026-12-06)
Revisit in Phase 6: the jack-in's burnout risk and intel chance should depend on V's Netrunner ability (and maybe Breach Protocol / cyberdeck), not only on the target's rank. Odds were lowered now (intel 55%-8%/rank).

### CONTACTS button on the hub (owner 17:28)
The hub's own row now holds GANGS, WORLD, CONTACTS in that order at the same place (buttons 440 wide, gap 30, from x 1450 so the row ends before DATABASE). CONTACTS opens the screen on its page directly. Pad: LT / RT still open GANGS / WORLD on the hub; CONTACTS is one tab right of WORLD (RB).

### No spoiler after a beating (owner 17:39)
Knocking a nemesis out no longer shows "<name> is down, not out. Now/Still <rank>..." (it gave away that they live and where they stand). The WORLD feed keeps the BeatenByV entry, and a climbed nemesis may still send a taunt text.

### Loot stays hidden while you can still ask (owner 17:40)
A refusal no longer frees the loot by itself: after one, the loot stays hidden while the fear panel offers another ask (fear risen enough) and comes back while they won't talk (`Director.NoteAsk` from the panel, `WithholdLoot`, `RefreshLoot` when it flips). Talking or jacking in frees it as before. Jacking in is always there to finish the interrogation.
### Lead route on map open (owner 17:02)
Log confirmed hover-select tracks the pin (route on the minimap). The game only lets the world map's own controller track a pin, so a lead picked in CONTACTS cannot start its route until the map exists: `Hooks/LeadPinTrackHook.reds` now also tracks the lead's pin once, a moment after the map opens (retries 4 x 0.8 s), without needing a hover.

### A world with goals of its own (owner 17:08)
- **Witnessed fights count.** `Director.OnWitnessedDeath` (from `DeathHook`, using the death event's instigator): a member of one nemesis faction killed by another within 150 m of V pushes the two factions' relation down by the feud shift (at most 4 an in-game hour), adds a BRAWL entry to the WORLD feed and, 35% of the time, exposes a member of the winning side (rank within what the heat lets out) as a lead with a hideout, with a notice.
- **More to come across.** Street groups come about 1.8x as often (22% per 10 s tick, 15 min cooldown), and 30% of them have two gangers of a rival faction (an enemy at war first) turn up 16 m away: the game's own gang hostility starts the fight (`RealNRAGE.Clash` tag, cleaned up with the group).
- CONTACTS lead text: "right where V is" when closer than 25 m; says the route starts when the map is opened.

### Nobody is sure to be dead (owner 17:12)
A kill with no doubt about it (explosion, headshot, lethal takedown) used to be final for non-heads and showed "<name> is dead". Now it takes the survival roll at once, silently, like a burnout (`CheatDeathPercent`: 10% for a plain ganger, 40%+5%/rank-10%/scar for named, min 10%, heads min 25%). Plain gangers killed for certain also get their 10% roll. A survivor comes back later as usual; V sees no message either way. Checking the body of an uncertain kill still makes sure.

### Loot comes back after the interrogation (owner 17:18)
Log check: the hold fires on the "Loot" layer (the `QualityRange_*` layers are only HUD range markers, not choices). The game only pushes a body's choices when its layer switches on, so after talk/jack-in/refusal `Director.RefreshLoot` switches the "Loot" layer off and on again (0.4 s) and the prompt returns at once.

### Spawns that cannot be seen and never float (owner 17:45)
Play test: a hunter spawned "behind V" inside a building, on an upper floor, and was then moved out of it, ending up floating at the floor's height. `Core/SpawnSpot.reds` (`RNSpawnSpot`) now picks every hunt and street-group spot (rivals too): a navmesh point 22-45 m (street groups 45-80 m) away that
1. is within 2.5 m of V's height (no rooftops or upper floors),
2. has the same cover as V (a 14 m raycast upward: indoors/under a roof only if V is),
3. cannot be seen: a Static raycast from V's eye is blocked (a wall in the way). If no such spot turns up in 14 tries, behind V (outside the camera's view) is accepted; otherwise the spawn waits and tries again.
Not covered yet: camps placed at a tracked lead's hideout (fixed place, spawned when V comes within 220 m).
4. **Reachable on foot** (owner 17:47: a hunter ended up on top of a container facing a wall): a navmesh path from the spot to V must exist, end within 5 m of V, and be no longer than 2x the straight line plus 15 m. Hunts and street groups use it; clashes are only height/cover/sight checked.

## Build 13 notes (2026-12-05)

- Hunts: `Hesitates` puts a hunt off by 0.1 h while `m_hasStreet` (a street group the mod spawned is active), so hunters
  never spawn into one.
- Body check: two checks out of combat near the body now call `RollSurvival` (silent), not `ConfirmDead`. `ConfirmDead`
  is no longer used.
- Hub row: buttons 410 wide, gap 45, left 1440, top 1658 (3840x2160 space); `RNMenuScreen` content is top-centred.
- The jack-in cable (personal link equip) was tried and reverted. A real animation needs a device workspot.

## An emptied gang draws its head out (2026-12-05, the owner 19:29)

When ranks 2 to 4 of a gang have no active member (presumed-dead survivors count as absent, as the pyramid shows them),
`NemesisDirector.Depleted(gang)` is true. Its head then may hunt V without a lead or the last heat stage: `MayHunt` allows him,
and `NextDue` gives a head with no grudge hate 25 and a Revenge origin (log line "head draws out"). He hunts like any
nemesis, with the boss body and health. When the ladder fills again he is hidden again, unless he has a grudge.

## Returning survivors act on their character (2026-12-05, the owner 19:30)

When a presumed-dead survivor's return time comes, their own mind picks between hunting V at once and quietly taking
their seat back off-screen. `RNMind.ReturnHuntPercent` = (2 x temper + (100 - loyalty)) / 3: hot tempers and the
disloyal hunt, the cold and the loyal go back to the ranks. Their own fixed roll per survival
(`RNMind.ReturnsHunting`, trait slot 10 + survivals) decides, so it is different for every return. A survivor who hunts skips
the truce, postponing and informant warning (`Hesitates`) and comes straight away; one who takes the seat back resurfaces
as before (`ResurfaceOffscreen`). Heads who may not hunt still resurface. Ambition is not used yet.

## Infighting and ambitious returners (2026-12-05, the owner 19:34)

- **Infighting** (`RNWorldSim.Infighting`, each world turn, off-screen): two idle members of one rank (not heads) fall out;
  per-rank chance 12 / 8 / 4 / 2 % for ranks 1 to 4. The winner has more temper plus ambition plus dice. Nobody dies: the
  loser drops one rank and the best of the rank below fills the empty seat (`FillSeat` with the loser skipped); a rank 1
  loser never drops (nobody drops from the bottom rank), they only gain a rival tie to the winner. WORLD shows INFIGHTING.
  Not built: an on-screen version (two gangers fighting where V can see).
- **Ambitious returners**: a survivor with ambition 70 or more who takes their seat back comes back one rank higher (not
  into the head's seat), and whoever held it moves down.

## Characters change; heads are off limits to the world (2026-12-05, the owner 19:37)

- **Traits move.** Temper, loyalty and ambition still start from the member's id, plus three saved shifts
  (`temperShift`, `loyaltyShift`, `ambitionShift`, at most 40 either way; `NemesisRecord.Nudge`). Nudges (temper, loyalty, ambition):
  beaten by V +3 / 0 / -4; cheated death -6 / 0 / +4; won an infight +3 / 0 / +5; lost one -4 / -6 / -8 (a rank lost) or -4 (at
  the bottom); won a feud +2 / 0 / +3; lost one 0 / -2 / -3; a tie of theirs died +4 / +3 / 0 (a rival's death: ambition +3);
  betrayed and won +2 / -5 / +6. Return choices (hunt or seat), betrayal and defection read the changed values.
- **Heads are never touched by events that don't involve V.** `RandomMember` (arrests, feuds, off-screen deaths) and
  `LoseOffscreen` skip rank 5; betrayal only aims at ranks 2 to 4 (a betrayer is rank 1 to 3); infighting is between members of
  the same rank 1 to 4, so rank 4 never fights the head. A head's seat changes only through V (or his own return).

## Handing over a crew member: queue and kill (2026-12-05, the owner 19:41)

Nobody is kicked out. If the old gang's bottom rank already has `BaseRecruits` (8) members, the handed-over member is
`queued` (off the ladder: `Active()` and `HoldsSeat` are false, they still hate V and may hunt) and takes a bottom place when one
opens (`TakeFromQueue`, run by `EnsureRoster` before new recruits are made), with a message each time. A hand-over also has a 25%
chance (`SendBackKillPercent`) that the gang kills them: permanent, no survival roll, with a message.

### Phase 6 ideas: spawning (owner 21:06, 2026-12-06)
- Look at how our gang members are spawned (placement, looks, grouping, arrival) and where it can be improved.
- Look at the game's own NPC spawns and whether we can reduce repetition (the same faces, outfits and groups) by influencing some of them.

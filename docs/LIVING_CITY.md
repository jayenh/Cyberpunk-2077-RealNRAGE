# Living City (Build 31)

One script file, `Core/LivingCity.reds` (system `RNLivingCity`, saved), plus small hooks in the Director, Street, Talk,
the vendor price hook and the CONTACTS / WORLD pages. Every part has a switch (CONTACTS > Settings > Living City
switches, two pages; saved as one bitmask, a set bit means OFF). Effects show through base-game channels (crowds,
phone, vendors, prices), not mod windows. Nothing here was compiled in game: the cloud lint is clean, the game has not run it.

| Part | What it does | Switch |
| --- | --- | --- |
| LC1a News | Deaths, wars, peace, hideout takeovers, arrests, betrayals and defections (not step-ups or new leaders) become "N54 NEWS" headline notices (max 4 a day, 2 h apart, 11 categories x 6-7 wordings) and vendors mention them. Vendors also say an unprompted line when V steps up to talk (once per person per 2 game hours) | News headlines |
| LC1b Reputation | Per-district respect and fear; shop prices move at most -10% / +25%; one line on WORLD | District reputation |
| LC1c Presence | Street Cred makes weak gangers flee; backup radio (a caller on a fight, 45-90 s, on foot or by car); fair warning text 2 game minutes before a rank 3+ hunt; "will remember you" for rank 2+ only | Street Cred presence, Backup calls, Backup notice |
| LC2a Turf | The district's holder (by hideouts) supplies 70% of street groups and traffic gangs; guard groups stand near a hideout; no repeat of the last 20 looks per gang | Turf shows on the street, Street activities, Crowd variety |
| LC2b Night and wakes | Street groups x1.5 at night, x0.6 by day; mourners gather when a rank 2+ member dies and turn on V if hurt | Night shift, Wakes |
| LC2c Aftermath | Off-screen killings, arrests and hideout takeovers can leave a scene V walks into (cops, cruiser, bodies, guards) | Aftermath scenes |
| LC3a Recognition | Harm only counts if a living member within 45 m detects V at 60+ (0-100) or V was identified there in the last 2 h; unseen harm waits in a pool (30 pts, 24 h) and is paid when V is next identified | Recognition |
| LC3b Adaptation | A survivor's next hunt reflects how V beat them (stat fallbacks: +speed/armour, +accuracy, +resistances, a netrunner escort) | Adaptive tactics |
| LC3c Contracts | A rank 1-3 member with ambition 70+ and loyalty 30- (heat stage 2 or lower) texts V a job on the seat above (2,000 + 1,500 x rank, 48 h). Accept in CONTACTS; the target becomes a lead. Kill unseen: paid, no heat, the employer steps up and owes V (a warning text before a hunt from their gang, -10% prices on their turf, one free sit-down). Seen: the employer denies it | Private contracts |
| LC3d Jack-in | Intel chance 55 - 8 x rank + 2 x (Int - 3) + deck (0/2/4/6/8) (+5 breach), 15..90; burnout 30 + 5 x rank - 2 x (Int - 3) - deck, 5..60 | (always on) |
| LC4a NCPD | Each gang pays NCPD in some districts (60% Tyger Claws / Valentinos / Sixth Street, 30% Maelstrom / Animals / Mox, 10% others; fixed by district). Unpaid hideouts are raided 4% per slow turn (not in Pacifica, Dogtown, the Badlands): emptied for 48 h and a rank 1-3 member arrested. CONTACTS "Tip off NCPD" (4,000) raids within 6 h | NCPD and gangs, NCPD tip-offs |
| LC4b Crackdowns | A gang at war with Arasaka or Militech gets a corp security scene (5 guards, gang dead) at one of its hideouts, one per corp per game day | Corp crackdowns |

## Decisions (recommendations taken; the owner asked not to be prompted)

1. Disguise removed (owner 23:44); recognition by detection only (spike S2).
2. Weapon swaps are unreliable (S7), so adaptive tactics use stat changes and escorts.
3. Settings: 17 switches on two pages of a sub-menu instead of one overflowing panel.
4. Paid-off districts are derived from the district and gang (no saved data) rather than rolled when a district changes hands.
5. NCPD empties a raided hideout for the existing 48 h (spec said 24 h).
6. Contract offers and the debt warning arrive as plain notices ("Text from ..."), not as RNText kinds, to avoid new saved text kinds.
7. Crackdowns are scenes (corp guards beside gang bodies), not a live corp-vs-gang fight, since cross-faction attitude changes are unproven.
8. Tip-offs add no heat even when V is identified (simpler); the raid is attributed to NCPD only.
9. Employer step-up only if a seat is free (`ClimbIfSeat`); otherwise the normal vacancy rules apply.
10. rules.yaml carries the numeric tunables; the in-code defaults match.

## Not built

- Street activities other than guarding (counter, drinking, dealing need prop workspots; spike S3 fallback).
- Crowd variety beyond our own spawns (spike S9 fallback: the game's crowd is untouched).
- Wakes use plain gangers, not named members; no lead shard on aftermath bodies; no NEWS tag in the WORLD feed.
- Gang gear bonus for gangs allied with a corp; new epithets for adaptations.
- Built since (play test 22:00, the owner 22:04): gang traffic reacts to any hit and to ramming (2 bumps in 15 s), and joins the game's own traffic lanes.
- Built (owner 22:09): civilian motorbikes in the game's traffic, added by the mod (`TickCivBikes`), as the traffic mix itself is world data.
- Backup arrives 70-110 m out (not 150 m) from a road or foot spot out of sight; the car option needs "Gang vehicles" on.
- The road-spawn bug (enemies standing on roads) belongs to the main build thread; the spawn code here uses the same `RoadNear` checks.

## Session 3 feedback review (2026-12-07)

Fixed: interrogation hints wrap in the fear panel; Respec uses the game's own reset (`ResetNewPerks` + `ResetAttributes`, with its `CanSellNewPerks` check), which leaves looted cyberware capacity shards alone; a fixer job never picks the member V has just downed (it was paid on the spot with no lead); no hunts, crew, street groups or prompts while V is Johnny (`IsReplacer`).
Open (options given to the owner): hunts or crew in the middle of story missions, crew spawn delay, cloaked fleeing gangers.

Built after the owner's answers (10:10): hunts, camps and street groups wait while V is on an active main or side quest objective (a tracked quest that is not active, or whose nearest marker is over 300 m away, does not count); crew come in 60% of hunts, as a text in their gang's voice (13 pools of 5, `Crew<Gang>`) 4 s after the hunter notice, arriving 10 s later; a ganger who cloaks and gets away survives without a roll, with the same hardening and adaptation as a survival roll. Gang traffic is not gated by quests yet.

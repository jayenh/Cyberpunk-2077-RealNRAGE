# Plan

The full plan (feature mapping from RDR2, architecture, persistence, risks, open questions) is a shared doc:
[Cyberpunk RealNRAGE: Mod Plan](https://claude.ai/artifact/J97BsyRmfBtyVGNyBufJ3S). This file is the short version
that lives with the code.

## In one paragraph

A fresh redscript mod on RED4ext and Codeware. It carries over the RDR2 mod's design (nemeses, grudges, gang
hierarchy, NPC memory and opinions) and none of its code or text. Everything is saved inside the game save, so loading
an older save rolls the world back with it. The first playable build is one gang, Tyger Claws, with a working nemesis
loop: hurt a ganger, he survives, gets promoted and chromed, and hunts V.

## Scope decisions (owner, 2026-12-04)

- **Public release on Nexus**, MIT licence. Everything is written fresh: no code or text from the RDR2 mod, enRAGE or RealNPCs.
- **Tyger Claws first** (Phase 1). The other gangs follow in Phase 2.
- **Corporations and NCPD are factions too**: Arasaka, Militech and NCPD can hold grudges, send people after V, and appear in the hierarchy.
- **CyberBane-style features are in scope**, built our own way: V's own crew, per-district reputation, diplomacy with gangs, informants, turf wars, permadeath and betrayal.
- **Romance is in scope** (it was cut from the RDR2 merge). The West World layer (NPCs waking up, hosts, loops) stays out.
- **Local AI and voice**: out of scope for now (owner, 2026-12-05). Dropped, not deferred.
- **Romance is out for now** (owner, 2026-12-06): the game already has it with its own characters.
- **Gang infighting stays off-screen** (owner, 2026-12-06): no on-screen infights are planned.
- **Game 2.5 only**, Steam. No backwards compatibility planned.
- **Dev environment partly in the cloud**: code, reviews and checks happen in the cloud and on GitHub; the game only runs on the dev PC for in-game tests.

## Where we are (2026-12-05)

Phases 0, 1 and 2 done and tested in game: all 13 factions with pyramid hierarchies and boss heads, interrogation and
leads, informants, mercy and V's crew, people V knows, district standing, diplomacy, messages, and the GANGS / WORLD /
CONTACTS screens. Phase 3 is in its in-game test: wars, hideouts and turf, ties and revenge, betrayal, minds, rumours,
full heat, stories (survivals, comebacks, heirs), interrogating downed gangers, talking to vendors (the informant
rework) and heat deciding who is about (street groups, capped reveals). Fear and intimidation when questioning a
captive is built too. Still to do for the Phase 3 gate: performance and save size on a long save. Phase 4 is the NPC
consistency layer (below). Details: [PHASE1.md](PHASE1.md), [PHASE2.md](PHASE2.md), [PHASE3.md](PHASE3.md)
and the README's Latest changes and status table.

## Phases and gates

| Phase | Scope | Gate to move on |
| --- | --- | --- |
| 0 | Dev setup; spikes for spawning, persistence and downed-NPC hooks | A spawned, named Tyger Claws ganger survives a save and reload |
| 1 | Tyger Claws only: records, grudges, hate tiers, survive and return with new chrome, promotions, hunters and ambushes, name and hate overlay, Nemesis screen, Mod Settings, debug commands | Two hours of play with no broken saves or stuck spawns |
| 2 | All gangs plus Arasaka, Militech and NCPD; hierarchies, succession, interrogation and intel, informants, spare and recruit into V's crew, acquaintances with like and fear, phone texts, district reputation, diplomacy | A full playthrough where the city clearly remembers V |
| 3 | Off-screen sim: wars, turf, hideouts changing hands, betrayal, revenge plots; minds, memories, ties, rumours, news feed | Performance and save size within budget on a long save |
| 4 | NPC consistency, as in RealNPCs: named-role NPCs (vendors, fixers, ripperdocs, recurring gang members) keep a persistent identity across spawns, remember what V did, hold opinions, talk and spread rumours accordingly, text V; romance is one part of it. Then polish and the Nexus release. Local AI and voice are out of scope. | NPCs V has dealt with are recognisably the same and react to V's history on a long save |
| 5 | Data layer and vehicles: war bands, car lists and tuning in TweakXL files (`r6/tweaks/RealNRAGE/`); hunts, clashes, parked cars and gang traffic by car or bike; civilian traffic clean-up built in Build 23 (gang-liveried vehicle records look plain, so civilians ride plain cars and bikes) | Vehicle arrivals confirmed in game; the rest needs testing |
| 6 | Possible later: jack-in odds and burn-out risk that depend on V's Netrunner skill (and maybe Breach Protocol or the cyberdeck) | Idea only (owner, 2026-12-06) |

## Rules of the road

- Port ideas, never code or written lines, from the RDR2 mod, enRAGE or RealNPCs.
- Keep rules (hate, fear, opinion, odds) as pure functions with no game calls, so they can be self-tested.
- Every feature switch is a runtime setting, never a compile-time constant.
- Persistent fields cannot hold `String`: store `CName`s or indices into content tables.
- Every spawn the mod makes carries the `RealNRAGE` tag, so the mod can find and clean up its own entities.

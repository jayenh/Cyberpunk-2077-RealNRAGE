# D-001: stack, persistence and how we work

Date: 2026-12-04. Decided by the owner, from the plan doc's open questions.

## Stack

- **redscript** for all mod logic, on **RED4ext** and **Codeware**. Later: TweakXL (character records for
  lieutenants and bosses), Mod Settings (options menu), RedFileSystem (export and backup), RedHttpClient (optional
  local AI, last phase).
- **Cyber Engine Tweaks** only for developer hotkeys and console commands. Players will not need it.
- **Game 2.5 only**, PC (Steam is the test platform). No 2.31 support planned.

## Persistence

- The world state lives in `persistent` fields of `RealNRAGE.Core.RealNRAGESystem`, a `ScriptableSystem`. It is saved
  inside each game save, so loading an older save rolls the world back with it.
- Persistent fields cannot hold `String`: use `CName` or indices into content tables. Nested classes need every saved
  field marked `persistent` too.
- Removing the mod and saving deletes its data from that save. The README will say so, and a later phase adds an
  export to JSON.
- The mod never asks the engine to persist its spawns (`persistState` and `persistSpawn` are false). A nemesis is a
  record; we spawn him when we want him, tagged `RealNRAGE`.

## Licence and sources

- Public release on Nexus, **MIT licence**.
- No code, text or data from the RDR2 RealNRAGE repository, enRAGE or RealNPCs. Their ideas guide the design; every
  line here is written fresh. The same goes for other Cyberpunk mods (CyberBane, Immersive NPCs and others): we
  build features like theirs our own way.

## How we work

- Code is written and reviewed in the cloud and on GitHub, through pull requests. The game only runs on the dev PC,
  for in-game tests (`tools/deploy.ps1`).
- Rules (hate, fear, opinion, odds) are pure functions with no game calls, so they can be checked without the game.
- Every feature switch is a runtime setting, never a constant.

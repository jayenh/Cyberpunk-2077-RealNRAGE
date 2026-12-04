# Cyberpunk 2077 RealNRAGE

A nemesis system and living-NPC mod for Cyberpunk 2077 (PC). Gang members you hurt, beat or let go remember you:
they survive, get promoted, come back with new chrome, and hunt V. The people V meets keep track of what V did and
how they feel about it.

It is a ground-up rewrite, for Night City, of the design of the owner's RDR2 mod RealNRAGE. **No code or written
content is taken from the RDR2 mod or the mods it was built from** (enRAGE, RealNPCs): only the ideas carry over.
See [docs/PLAN.md](docs/PLAN.md).

## Status

Phase 0: setting up and proving the risky parts. Nothing is playable yet.

| Phase | What | State |
| --- | --- | --- |
| 0 | Repo, dev setup, three spikes (spawn a named ganger, save a record in the game save, catch a downed NPC) | In progress |
| 1 | The nemesis loop for one gang (Tyger Claws): first playable | Not started |
| 2 | Every gang, and the people V knows | Not started |
| 3 | A city that moves without V | Not started |
| 4 | Extras and release | Not started |

## Requirements (for players, once there is something to play)

Cyberpunk 2077 **2.5** on PC, with:

| Framework | Version tested | Why |
| --- | --- | --- |
| [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) | 1.31.1 | Loads native plugins |
| [redscript](https://github.com/jac3km4/redscript/releases/tag/v0.5.32) | 0.5.32 (not 1.0.x yet: it rejects Codeware 1.21.6) | The language the mod is written in |
| [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) | 1.21.6 | Spawning, game callbacks, UI |

More (TweakXL, Mod Settings, RedFileSystem) join as later phases need them. Cyber Engine Tweaks is only needed
for the developer commands.

## Layout

```
mod/                 mirrors the game folder; tools/deploy.ps1 copies it into your game
  r6/scripts/RealNRAGE/Core/      the mod's system and its saved records
  r6/scripts/RealNRAGE/Spikes/    Phase 0 experiments, removed once each question is answered
  bin/x64/plugins/cyber_engine_tweaks/mods/RealNRAGE-dev/   developer hotkeys (CET), not shipped to players
docs/
  PLAN.md            the plan, summarised, with a link to the full plan doc
  SETUP.md           setting up a dev PC from nothing
  spikes/PHASE0.md   how to run each spike and what to write down
  decisions/         decisions and why
tools/deploy.ps1     copy mod/ into the game, optionally launching it
tools/lint.sh        type-check mod/ against the game's compiled scripts, no game needed
```

## Credits

Built on [RED4ext](https://github.com/WopsS/RED4ext), [redscript](https://github.com/jac3km4/redscript),
[Codeware](https://github.com/psiberx/cp2077-codeware) and
[Cyber Engine Tweaks](https://github.com/maximegmd/CyberEngineTweaks). Cyberpunk 2077 belongs to CD PROJEKT RED.
This is a fan project, not affiliated with or endorsed by them.

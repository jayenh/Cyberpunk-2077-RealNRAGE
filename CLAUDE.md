# Notes for Claude working in this repo

- Read `docs/PLAN.md` and `docs/decisions/` first. The full plan doc is linked from `docs/PLAN.md`.
- This mod is going public under MIT. Never copy code, text or data from the RDR2 RealNRAGE repo
  (jayenh/rdr2-mod-merge), enRAGE, RealNPCs or other Cyberpunk mods. Ideas only.
- Language is redscript (`.reds`) under `mod/r6/scripts/RealNRAGE/`. `mod/` mirrors the game folder.
- The game cannot run in the cloud. Anything that needs the game (compiling against the game's scripts, in-game
  tests) is done by James on his PC with `tools/deploy.ps1`. Say clearly when code has not been compiled or run.
- Persistent fields: no `String`; mark nested classes' fields `persistent` too.
- Every spawned entity carries the `RealNRAGE` tag.
- Log with `RNLog(...)` (with CET installed it goes to `bin\x64\plugins\cyber_engine_tweaks\gamelog.log`; compile errors are in `r6\logs\redscript_rCURRENT.log`).
- One game hook per file where the signature is unverified, so a wrong one can be deleted alone.
- Target game version 2.5 only.

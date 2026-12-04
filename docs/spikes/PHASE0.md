# Phase 0 spikes

Three small experiments that answer the riskiest technical questions before Phase 1. None of this code is meant to
last: once a spike's question is answered, its result goes in this file and the spike is replaced by real code.

**The scripts type-check against the game's own compiled scripts** (2.5, redscript 0.5.32, Codeware 1.21.6) using
`tools/lint.sh`, but they have not run in game yet. If redscript reports an error at start-up, copy the message from
`r6\logs\redscript_rCURRENT.log` into the project thread; each hook lives in its own file so one bad hook can be
deleted without losing the rest.

## Before you start

1. Follow [SETUP.md](../SETUP.md) to step 4 (game 2.5, RED4ext, redscript, CET, Codeware).
2. `.\tools\deploy.ps1 -GameDir "<your game folder>"`
3. Start the game. In the CET overlay, open **Bindings** and give keys to the five `RealNRAGE-dev` hotkeys.
4. Load your test save (Japantown is Tyger Claws territory; any quiet street outside a mission will do).
5. Keep `bin\x64\plugins\cyber_engine_tweaks\gamelog.log` open in an editor that reloads (VS Code does). Lines start `[RealNRAGE]`.

## Spike A: spawning

**Question:** can we spawn a gang member of our choosing, in front of V, who fights?

1. Press **Spike: spawn a new named ganger**.
2. Expected log: `new record #1 ...`, `spawn requested ...`, then `attached and hostile: ...` with an `appearance=` filled in.
3. Expected in game: a gang member appears about 8 m ahead and attacks V.

The default record is an Animals bouncer from Codeware's documentation, chosen because it is known to exist. Find a
Tyger Claws record: CET overlay > **Tweak Browser**, search `tyger`, pick a `Character.` record that looks like a
grunt, then in the CET console:

```lua
Game.GetScriptableSystemsContainer():Get("RealNRAGE.Spikes.SpawnSpike"):SetRecord("Character.<the record>", "TygerClaws")
```

and spawn again. Try a few; note which spawn armed and fight properly.

**Write down:** did he appear, did he fight, which Tyger Claws records work, anything odd (stands idle, T-pose,
falls through the floor, no weapon).

## Spike B: persistence

**Question:** does a record in the mod's `persistent` fields survive a save and reload, and can we bring the same man
back?

1. With at least one record (spike A), press **Log every nemesis record** and note the output.
2. Make a **manual save**. Quit to the main menu. Load that save.
3. Expected log right after loading: `restored from save ...: N records`, followed by the same records as before,
   with the same handle, record and appearance.
4. Press **Spike: respawn the newest saved nemesis**: the same-looking man should appear.
5. Load an **older** save from before spike A: expect `0 records`. This proves the world rolls back with the save.

**Write down:** counts before and after, whether every field matched, whether the respawn looked the same.

## Spike C: catching a downed NPC

**Question:** can we tell that V downed or killed someone, which gang they were in, and whether they were one of ours?

1. Spawn a ganger (spike A) and fight him: once killing him, once with a non-lethal weapon or takedown.
2. Also fight an ordinary gang member the game spawned.
3. Expected log lines: `death: Character.<record> gang=<gang> byV=true ...` or `defeated: ...`, with `NEMESIS #n ...`
   appended for our own spawns (beaten count and hate go up when defeated, `alive=false` when dead).

**Write down:** which of `death` and `defeated` fire, for lethal and non-lethal; whether `byV` was right (also try an
NPC killed by someone else, e.g. police); whether the gang name is right; whether `DefeatHook.reds` or
`DeathHook.reds` had to be deleted to compile.

## Gate

Phase 0 is done when a spawned, named Tyger Claws ganger survives a save and reload (spikes A and B pass) and we know
which hook tells us V downed someone (spike C). Then the results below are filled in and Phase 1 starts.

## Results

| Spike | Date | Result | Notes |
| --- | --- | --- | --- |
| A spawning | 2026-12-04 | Pass | Animals record spawned hostile 8 m ahead; appearance recorded on attach; F7 removed him. Bug: respawn while he was alive made a second copy. Fixed and retested 2026-12-04 17:15: respawn refuses while he is in the world. Both checks agree (`DynamicEntitySystem.IsPopulated` on a per-record tag, and `IsSpawned`/`IsSpawning` on the stored EntityID). |
| B persistence | 2026-12-04 | Pass | Records come back from a save; respawn after reload brings the same man with the same appearance (Tyger Claws #7); a save from before the mod shows 0 records. Some records looked stale (appearance None, defeat missing) because F5 was also the game's Quick Save key, so the save was taken the instant before spawn. Dev keys are now F2/F6/F7/F8/F10 (all unbound in the game's inputUserMappings.xml). |
| C downed NPC | 2026-12-04 | Pass | Kill: `death ... byV=true`, record alive=false. Non-lethal takedown: `defeated ... byV=true`, beaten=1, hate=10, alive=true. Game-spawned Tyger Claws deaths seen with gang=TygerClaws (records `Character.lch_tyger_claws_biker1_melee1_baseball_ma`, `..._tireiron_ma`). |

Logs: `RNLog` lines go to CET's `bin\x64\plugins\cyber_engine_tweaks\gamelog.log`, written in batches (closing the game flushes it).

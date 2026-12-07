# Setting up a dev PC from nothing

About an hour, once. Versions are the ones known to work with game 2.5 as of 2026-12-04
([compatibility tracker](https://modsafe.app/cyberpunk-2077/)). Check each project page before updating any of them:
a game patch breaks the stack for days or weeks, so turn off automatic game updates while developing.

## 1. The game

- Cyberpunk 2077 **2.5** (Steam, GOG or Epic). Phantom Liberty is optional for Phase 0 and 1.
- Turn off automatic updates in your launcher.
- Start the game once without mods, load a save, quit. That proves the clean game works before anything is added.
- Back up your saves: `%USERPROFILE%\Saved Games\CD Projekt Red\Cyberpunk 2077`.

Your game folder is usually one of:

| Store | Folder |
| --- | --- |
| Steam | `C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077` |
| GOG | `C:\Program Files (x86)\GOG Galaxy\Games\Cyberpunk 2077` |
| Epic | `C:\Program Files\Epic Games\Cyberpunk2077` |

## 2. The framework stack

Download each from Nexus (manual download) and extract it **into the game folder**, keeping its folders. Install in
this order:

| # | Framework | Version | Lands in |
| --- | --- | --- | --- |
| 1 | [RED4ext](https://www.nexusmods.com/cyberpunk2077/mods/2380) | 1.31.1 | `bin\x64\winmm.dll`, `red4ext\` |
| 2 | [redscript](https://github.com/jac3km4/redscript/releases/tag/v0.5.32) | **0.5.32** (`redscript-v0.5.32-windows.zip`). Not 1.0.x: redscript 1.0.4 rejects Codeware 1.21.6's own scripts at launch | `engine\`, `r6\config\` |
| 3 | [Cyber Engine Tweaks](https://www.nexusmods.com/cyberpunk2077/mods/107) | 1.38.1 | `bin\x64\plugins\` |
| 4 | [Codeware](https://www.nexusmods.com/cyberpunk2077/mods/7780) | 1.21.6 | `red4ext\plugins\Codeware\` |
| 5 | [TweakXL](https://www.nexusmods.com/cyberpunk2077/mods/4197) | 1.12.2 | `red4ext\plugins\TweakXL\` |
| 6 | [ArchiveXL](https://www.nexusmods.com/cyberpunk2077/mods/4198) | 1.28.13 | `red4ext\plugins\ArchiveXL\` |

Start the game. CET asks you to pick an overlay key on first run (Home or ` are common). Load a save and check:

- the CET overlay opens;
- `red4ext\logs\red4ext.log` lists Codeware as loaded;
- `r6\logs\redscript_rCURRENT.log` ends without errors.

TweakXL (data files) and ArchiveXL (the asset archive) are required since the data-layer build.

### Building the asset archive

`mod\archive\pc\mod\RealNRAGE.archive` is built from the sources in `tools\assets\` with the
[WolvenKit CLI](https://github.com/WolvenKit/WolvenKit/releases) 9.1.x (`WolvenKit.Console-9.1.1.zip`), on a Windows PC:

```powershell
.\tools\pack.ps1 -WolvenKit "<path>\WolvenKit.CLI.exe" -GameDir "<game folder>"
```

It writes WolvenKit JSON into `build\json`, converts it, and packs `RealNRAGE.archive` plus the generated
`RealNRAGE.archive.xl` into `mod\archive\pc\mod\`. Commit the rebuilt archive with the source change: players install
straight from the repository ZIP. The cloud cannot run WolvenKit; there, change the sources and say the archive needs
a rebuild.

The developer keys (CET overlay > Bindings > RealNRAGE-dev) are listed in the README. Avoid F5 and F9 (the game's
quick save and quick load), F11 and F12 (Steam), and the navigation keys.

## 3. Tools

| Tool | Why |
| --- | --- |
| [Git for Windows](https://git-scm.com/download/win) | Clone and commit |
| [VS Code](https://code.visualstudio.com/) + the **Redscript** extension (by jac3km4) | Editing `.reds` with errors and completion. Point the extension's game directory setting at your game folder |
| [WolvenKit](https://wiki.redmodding.org/wolvenkit) (latest stable) | Browse character records (`Character.*`), appearances and factions; find Tyger Claws record names |
| PowerShell 5+ (built in) | Runs `tools\deploy.ps1` |

## 4. The dev loop

```powershell
git clone https://github.com/jayenh/Cyberpunk-2077-RealNRAGE.git
cd Cyberpunk-2077-RealNRAGE
.\tools\deploy.ps1 -GameDir "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
```

`deploy.ps1` copies everything under `mod\` into the game folder (scripts, and the developer CET hotkeys) and lists
what it copied. Add `-Launch` to start the game afterwards. The game must be closed while deploying: redscript compiles
the scripts at launch.

If the scripts don't compile, the game shows a redscript error window at start-up, and the full message is in
`r6\logs\redscript_rCURRENT.log`. The mod's own log lines (`[RealNRAGE] ...`) go to CET's `bin\x64\plugins\cyber_engine_tweaks\gamelog.log`.

## 5. Checking scripts without the game

`tools/lint.sh` type-checks `mod/` against a copy of the game's compiled scripts (`r6\cache\final.redscripts`) and
Codeware's scripts, using a redscript 0.5.32 command-line build. It catches most compile errors before a launch:

```bash
tools/lint.sh <final.redscripts> <Codeware Scripts folder> <redscript-cli>
```

It also fails if any faction in `RNRules.NemesisFactions()` has no chrome records or names (regenerate with
`tools/gen/`). A clean run prints `lint: mod/ is clean`. It can't catch wrong game behaviour: that still needs an in-game test.

## 6. A test save

Make a dedicated save for testing, ideally standing in a quiet street in Japantown, Westbrook (Tyger Claws territory), outside any
mission. The dev keys and the mod spawn hostile NPCs; never test on a save you care about without a backup.

-- RealNRAGE developer hotkeys. Not shipped to players (tools/deploy.ps1 -NoDev leaves this out).
-- Bind the keys in the CET overlay: Bindings > RealNRAGE-dev. Not F5/F9: the game quick-saves/loads on them.
-- Free in the game's r6\config\inputUserMappings.xml (2.5): F2, F6, F7, F8, F10, F11 and [ ] ; ' , . / \. Steam uses F11 (clip) and F12 (screenshot). Used: F1, F3, F4, F5, F9, Home.
-- James's PC: F2 spawn, F6 promote the next nemesis, F7 despawn, F8 log records, F10 clear, ] send the next nemesis now (not F11: Steam's clip key).
-- (rn_respawn_last is a Phase 0 spike key, now unbound.)
-- Output goes to bin\x64\plugins\cyber_engine_tweaks\gamelog.log (lines start with [RealNRAGE]).

local function system(name)
    local container = Game.GetScriptableSystemsContainer()
    if not container then return nil end
    local sys = container:Get(name)
    if not sys then
        print("[RealNRAGE-dev] " .. name .. " not found: did the scripts compile? Check redscript_rCURRENT.log")
    end
    return sys
end

local function core() return system("RealNRAGE.Core.RealNRAGESystem") end
local function spawner() return system("RealNRAGE.Spikes.SpawnSpike") end
local function director() return system("RealNRAGE.Nemesis.NemesisDirector") end

registerForEvent("onInit", function()
    print("[RealNRAGE-dev] loaded")
end)

registerHotkey("rn_spawn_new", "Spike: spawn a new named ganger", function()
    local s = spawner(); if s then s:SpawnNew() end
end)

registerHotkey("rn_respawn_last", "Spike: respawn the newest saved nemesis", function()
    local s = spawner(); if s then s:RespawnLast() end
end)

registerHotkey("rn_despawn_all", "Spike: despawn everything RealNRAGE spawned", function()
    local s = spawner(); if s then s:DespawnAll() end
end)

registerHotkey("rn_dump", "Log every nemesis record in this save", function()
    local c = core(); if c then c:DumpRecords() end
end)

registerHotkey("rn_clear", "Delete every nemesis record in this save", function()
    local c = core(); if c then c:ClearRecords() end
end)

registerHotkey("rn_hunt_now", "Nemesis: send the angriest waiting nemesis after V now", function()
    local d = director(); if d then d:HuntNow() end
end)

registerHotkey("rn_promote", "Nemesis: promote the angriest waiting nemesis one rank (new chrome)", function()
    local d = director(); if d then d:PromoteNext() end
end)

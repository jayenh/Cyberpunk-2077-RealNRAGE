-- RealNRAGE developer hotkeys. Not shipped to players (tools/deploy.ps1 -NoDev leaves this out).
-- Bind the keys in the CET overlay: Bindings > RealNRAGE-dev. Not F5/F9: the game quick-saves/loads on them.
-- Free in the game's r6\config\inputUserMappings.xml (2.5): F2, F6, F7, F8, F10, F11 and [ ] ; ' , . / \. Steam uses F11 (clip) and F12 (screenshot). Used: F1, F3, F4, F5, F9, Home.
-- James's PC: F2 spawn, F6 promote the next nemesis, F7 despawn, F8 log records, F10 clear, ] send the next nemesis now (not F11: Steam's clip key),
--   [ hierarchy window, ' next gang in the window, ; kill the head of a gang (opens seats down the ladder),
--   \ the streets move on (an off-screen world tick now), - start a war, = more fear, . boss test, , informants, / crew,
--   Pause: the next survival and escape succeed. Free for later: Del, PgUp, PgDn, End, Insert (Home is the CET overlay).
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

-- ---- hierarchy window ----
-- Shows each gang's pyramid, head first, coloured by rank like the nameplate frames (RNRules.RankColor).
-- Opens with [ and stays on screen; ' moves to the next gang. With the CET overlay open (Home) the gang buttons
-- can be clicked too.

local rankColour = {
    [1] = {0.78, 0.78, 0.78}, [2] = {0.35, 0.86, 0.39}, [3] = {0.27, 0.63, 1.0},
    [4] = {0.75, 0.35, 1.0},  [5] = {1.0, 0.75, 0.16},
}

local hier = { open = false, gangs = {}, index = 1, rows = {}, nextRefresh = 0 }

local function split(s)
    local out = {}
    for part in (s .. "|"):gmatch("(.-)|") do out[#out + 1] = part end
    return out
end

local function refreshHierarchy()
    local d = director()
    if not d then return end
    if #hier.gangs == 0 then
        for _, line in ipairs(d:FactionList() or {}) do
            local p = split(line)
            hier.gangs[#hier.gangs + 1] = { key = p[1], name = p[2] }
        end
    end
    local g = hier.gangs[hier.index]
    if not g then return end
    hier.rows = {}
    for _, line in ipairs(d:HierarchyRows(g.key) or {}) do
        local p = split(line)
        hier.rows[#hier.rows + 1] = {
            rank = tonumber(p[1]) or 1, title = p[2], name = p[3], hate = tonumber(p[4]) or 0,
            beaten = tonumber(p[5]) or 0, scars = tonumber(p[6]) or 0, state = p[7], hours = p[8],
            alive = p[9] == "true",
        }
    end
end

local function drawMember(r)
    local c = rankColour[r.rank] or rankColour[1]
    local line = "  " .. r.name
    if r.hate > 0 then
        line = line .. "   [grudge: hate " .. r.hate .. ", beaten by V " .. r.beaten .. ", scars " .. r.scars
        if r.state == "waiting" then
            line = line .. ", comes for V in " .. r.hours .. " h]"
        else
            line = line .. ", " .. r.state .. "]"
        end
    end
    ImGui.TextColored(c[1], c[2], c[3], 1.0, line)
end

local function drawHierarchy()
    if os.clock() >= hier.nextRefresh then
        refreshHierarchy()
        hier.nextRefresh = os.clock() + 1.0
    end
    local g = hier.gangs[hier.index]
    ImGui.SetNextWindowSize(520, 560, ImGuiCond.FirstUseEver)
    if ImGui.Begin("RealNRAGE hierarchy") then
        if #hier.gangs == 0 then
            ImGui.Text("No gangs yet: load a save first.")
        else
            for i, gang in ipairs(hier.gangs) do
                if i > 1 and (i - 1) % 5 ~= 0 then ImGui.SameLine() end
                if ImGui.Button(gang.name .. "##rn" .. i) then
                    hier.index = i
                    hier.nextRefresh = 0
                end
            end
            ImGui.Separator()
            ImGui.Text(g.name .. "   (' next gang, [ close)")
            local fallen = {}
            local lastRank = nil
            for _, r in ipairs(hier.rows) do
                if not r.alive then
                    fallen[#fallen + 1] = r
                else
                    if r.rank ~= lastRank then
                        local c = rankColour[r.rank] or rankColour[1]
                        ImGui.Spacing()
                        ImGui.TextColored(c[1], c[2], c[3], 1.0, r.title)
                        lastRank = r.rank
                    end
                    drawMember(r)
                end
            end
            if #fallen > 0 then
                ImGui.Spacing()
                ImGui.Separator()
                ImGui.Text("Fallen")
                for _, r in ipairs(fallen) do
                    ImGui.TextColored(0.5, 0.5, 0.5, 1.0, "  " .. r.name .. " (was " .. r.title .. ")")
                end
            end
        end
    end
    ImGui.End()
end

registerForEvent("onDraw", function()
    if hier.open then drawHierarchy() end
end)

registerHotkey("rn_hierarchy", "Hierarchy window: show or hide", function()
    hier.open = not hier.open
    hier.nextRefresh = 0
end)

registerHotkey("rn_hierarchy_next", "Hierarchy window: next gang", function()
    if #hier.gangs > 0 then
        hier.index = hier.index % #hier.gangs + 1
        hier.nextRefresh = 0
    end
end)

registerHotkey("rn_world_tick", "Dev: the streets move on (every faction rolls for feuds, arrests, deaths)", function()
    local d = director(); if d then d:WorldTickNow() end
end)

registerHotkey("rn_open_seat", "Dev: the head of the angriest nemesis's gang dies (seats open down the ladder)", function()
    local d = director(); if d then d:OpenSeat() end
end)

registerHotkey("rn_boss_test", "Dev: the head of the next faction comes after V now, as a boss (one faction per press)", function()
    local d = director(); if d then d:BossTest() end
end)

registerHotkey("rn_dev_text", "Dev: a text from a vendor V knows (longest wording), to check size and sound", function()
    local d = director(); if d then d:DevText() end
end)

registerHotkey("rn_dev_street", "Dev: a street group of a local faction turns up near V now", function()
    local d = director(); if d then d:DevStreet() end
end)

registerHotkey("rn_dev_informants", "Dev: every vendor you know becomes an informant on your next visit", function()
    local d = director(); if d then d:DevInformants() end
end)

registerHotkey("rn_dev_crew", "Dev: the angriest waiting nemesis (below rank 4) joins V's crew", function()
    local d = director(); if d then d:DevJoinCrew() end
end)

registerHotkey("rn_dev_standing", "Dev: the faction that hates V most fears V 10 more (lets the next rank out)", function()
    local d = director(); if d then d:DevStanding() end
end)

registerHotkey("rn_dev_war", "Dev: the faction that hates V most goes to war with its main rival, then a world turn", function()
    local d = director(); if d then d:DevWar() end
end)

registerHotkey("rn_dev_lucky", "Dev: the next nemesis left for dead survives, and the next one who can run gets away", function()
    local d = director(); if d then d:DevLucky() end
end)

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

registerHotkey("rn_promote", "Nemesis: the angriest waiting nemesis climbs a rank if a seat above is empty", function()
    local d = director(); if d then d:PromoteNext() end
end)

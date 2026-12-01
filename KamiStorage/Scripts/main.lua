--[[
    KamiStorage - Grounded 2 (UE4SS Lua)
    Bigger stacks, chests and pallets, set from the KamiHub menu (or config.ini).
    Nothing in the game files is replaced: the mod changes the values while you play.

      Stacks : GlobalItemData.StackSizes (every stack size tag that is above 1)
      Chests : InventoryComponent.DefaultMaxSize of every StorageBuilding
      Pallets: Capacity of every TypeRestrictedStorageBuilding
      Backpack: logs, stems and grass planks go in the backpack instead of on your shoulders

    Base values: by default the mod multiplies the game's own size. A line "Base_<class> = N" in
    config.ini gives the size to multiply instead (used to keep chests exactly as big as an old mod made them).
--]]

-- Loops run on the game thread. A LoopAsync thread runs this mod's Lua at the same time as the game
-- thread runs its callbacks (new objects, hooks), which can corrupt the mod's Lua state and crash the game.
local LoopAsync = function(ms, fn)
    if LoopInGameThreadWithDelay then return LoopInGameThreadWithDelay(ms, function() fn() end) end
    return _G.LoopAsync(ms, fn)
end


local VERSION = "1.0.0"
local VERBOSE = false
local SCAN_SECONDS = 60 -- full re-check (new chests and pallets are also caught the moment they are created)

local function log(fmt, ...)
    print(string.format("[KamiStorage] " .. fmt .. "\n", ...))
end

local MOD_DIR
do
    local ok, src = pcall(function() return debug.getinfo(1, "S").source end)
    if ok and src then MOD_DIR = src:gsub("^@", ""):match("^(.*[\\/])Scripts[\\/][^\\/]*$") end
    MOD_DIR = MOD_DIR or "ue4ss\\Mods\\KamiStorage\\"
end
local CONFIG_FILE = MOD_DIR .. "config.ini"

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------
local DEFAULTS = {
    Enabled = true, StacksOn = false, StackSize = "999",
    ChestsOn = false, ChestSize = "huge", PalletsOn = false, PalletSize = "10", NoHaulOn = false,
}

-- The game's own sizes (Grounded 2 0.6), so the options are right even while an old storage .pak is installed
local CHEST_GAME = {
    BP_Storage_C = 20, BP_Storage_SideTable_C = 30, BP_Storage_Big_C = 40, BP_Storage_TrashCan_C = 40,
    BP_Storage_Dresser_Short_C = 50, BP_Storage_Dresser_Tall_C = 50, BP_Storage_Dresser_Armoire_C = 50,
    BP_Storage_Tier3_C = 60, BP_Storage_Cask_C = 60, BP_StorageFridge_C = 20,
}
-- "Huge": the sizes the Better Storages (Huge) mod used, so chests filled with it keep everything
local CHEST_HUGE = {
    BP_Storage_C = 50, BP_Storage_SideTable_C = 50, BP_Storage_Big_C = 60, BP_Storage_TrashCan_C = 60,
    BP_Storage_Dresser_Short_C = 70, BP_Storage_Dresser_Tall_C = 70, BP_Storage_Dresser_Armoire_C = 70,
    BP_Storage_Tier3_C = 70, BP_Storage_Cask_C = 70, BP_StorageFridge_C = 70,
}
local PALLET_GAME = {
    BP_LogStorage_C = 21, BP_PlankStorage_C = 24, BP_LogStorage_Tier3_C = 60, BP_PlankStorage_Tier3_C = 60,
}
do
    local chunk = loadfile(MOD_DIR .. "menu.lua", "t", {})
    local ok, def = pcall(chunk or error)
    if ok and type(def) == "table" then
        for _, item in ipairs(def.items) do if item.key then DEFAULTS[item.key] = item.default end end
    end
end

local Config, Base = {}, {}
local lastText, changed = nil, true

local function readConfig()
    local f = io.open(CONFIG_FILE, "r")
    if not f then return false end
    local text = f:read("a")
    f:close()
    if text == lastText then return true end
    lastText, changed = text, true
    for k, v in pairs(DEFAULTS) do Config[k] = v end
    Base = {}
    for line in text:gmatch("[^\r\n]+") do
        local k, v = line:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if k and not line:match("^%s*;") then
            local cls = k:match("^Base_(.+)$")
            if cls and tonumber(v) then
                Base[cls] = tonumber(v)
            elseif DEFAULTS[k] ~= nil then
                if type(DEFAULTS[k]) == "boolean" then Config[k] = (v == "true" or v == "1")
                else Config[k] = v end
            end
        end
    end
    log("settings loaded")
    return true
end

if not readConfig() then
    local f = io.open(CONFIG_FILE, "w")
    if f then
        f:write("; KamiStorage settings - change them in the KamiHub menu or here\n")
        for _, k in ipairs({ "Enabled", "StacksOn", "StackSize", "ChestsOn", "ChestSize", "PalletsOn", "PalletSize", "NoHaulOn" }) do
            f:write(k .. " = " .. tostring(DEFAULTS[k]) .. "\n")
        end
        f:close()
    end
    readConfig()
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function valid(o)
    if o == nil then return false end
    local ok, v = pcall(function() return o:IsValid() end)
    return ok and v == true
end

local function addr(o)
    local ok, a = pcall(function() return o:GetAddress() end)
    return ok and tostring(a) or nil
end

local function className(o)
    local ok, n = pcall(function() return o:GetClass():GetFName():ToString() end)
    return ok and n or "?"
end

local function num(s, fallback) return tonumber(s) or fallback end

-- tracked values: the game's value and what the mod wrote
local Track = {}
local function same(a, b) return math.abs(a - b) < 0.01 end

local function apply(obj, prop, want)
    if not valid(obj) then return end
    local key = (addr(obj) or "?") .. "." .. prop
    local ok, cur = pcall(function() return obj[prop] end)
    if not ok or type(cur) ~= "number" then return end
    local t = Track[key]
    if t and not same(cur, t.written) then t.game = cur
    elseif not t then t = { obj = obj, prop = prop, game = cur } end
    local target = want(t.game)
    if target == nil then
        if Track[key] then
            if not same(cur, t.game) then pcall(function() obj[prop] = t.game end) end
            Track[key] = nil
        end
        return
    end
    target = math.floor(target + 0.5)
    t.written = target
    Track[key] = t
    if not same(cur, target) then
        pcall(function() obj[prop] = target end)
        if VERBOSE then log("%s %s %d -> %d", className(obj), prop, t.game, target) end
    end
end

---------------------------------------------------------------------------
-- Stacks
---------------------------------------------------------------------------
local Stacks = { game = {}, reported = false }

local function applyStacks()
    local gid = FindFirstOf("GlobalItemData")
    if not valid(gid) then return end
    local on = Config.Enabled and Config.StacksOn
    local size = math.floor(num(Config.StackSize, 999))
    local list = {}
    local ok, err = pcall(function()
        gid.StackSizes:ForEach(function(key, value)
            local tag = "?"
            pcall(function() tag = key:get().TagName:ToString() end)
            local cur = value:get()
            local game = Stacks.game[tag]
            if game == nil or (Stacks.written and Stacks.written[tag] ~= cur) then
                game = cur
                Stacks.game[tag] = cur
            end
            list[#list + 1] = string.format("%s=%d", tag, game)
            local target = game
            if on and game > 1 then target = math.max(game, size) end
            Stacks.written = Stacks.written or {}
            Stacks.written[tag] = target
            if cur ~= target then value:set(target) end
        end)
    end)
    if not ok then log("stacks: could not change the stack sizes (%s)", tostring(err)) return end
    if not Stacks.reported then
        Stacks.reported = true
        local bonus = "?"
        pcall(function() bonus = tostring(gid.ItemStackBonusPerTier) .. " x " .. tostring(gid.MaxItemStackTier) end)
        log("game stack sizes: %s (upgrade bonus per tier %s)", table.concat(list, " "), bonus)
    end
end

local stacksDone = false
local function applyStacksEarly()
    if stacksDone then return end
    if valid(FindFirstOf("GlobalItemData")) then
        stacksDone = true
        applyStacks()
    end
end

---------------------------------------------------------------------------
-- Chests and pallets
---------------------------------------------------------------------------
local Reported = {}
local function report(kind, cls, value)
    if Reported[cls] then return end
    Reported[cls] = true
    log("game %s size: %s = %d", kind, cls, value)
end

local function chestTarget(cls, game)
    if not (Config.Enabled and Config.ChestsOn) then return nil end
    if Config.ChestSize == "huge" then
        -- known chest: the Huge size; any other chest: 2.5 x (the Huge mod's smallest step)
        return CHEST_HUGE[cls] or math.max(game, math.floor((Base[cls] or CHEST_GAME[cls] or game) * 2.5))
    end
    return (Base[cls] or CHEST_GAME[cls] or game) * num(Config.ChestSize, 2)
end

local function palletTarget(cls, game)
    if not (Config.Enabled and Config.PalletsOn) then return nil end
    return (Base[cls] or PALLET_GAME[cls] or game) * num(Config.PalletSize, 10)
end

local function applyChest(b)
    local ok, inv = pcall(function() return b.InventoryComponent end)
    if not ok or not valid(inv) then return false end
    local cls = className(b)
    apply(inv, "DefaultMaxSize", function(game)
        report("chest", cls, game)
        return chestTarget(cls, game)
    end)
    return true
end

local function applyPallet(b)
    local cls = className(b)
    if cls:find("Egg") then return end -- egg storage holds one egg: not a pallet
    apply(b, "Capacity", function(game)
        report("pallet", cls, game)
        if game <= 1 then return nil end
        return palletTarget(cls, game)
    end)
end

local function applyStorage()
    local chests, pallets = 0, 0
    for _, b in ipairs(FindAllOf("StorageBuilding") or {}) do
        if applyChest(b) then chests = chests + 1 end
    end
    for _, b in ipairs(FindAllOf("TypeRestrictedStorageBuilding") or {}) do
        pallets = pallets + 1
        applyPallet(b)
    end
    if VERBOSE then log("%d chests, %d pallets", chests, pallets) end
end

-- Chests and pallets also get their size the moment the game creates them, before the save fills them,
-- so nothing above the game's own size is dropped while a world loads.
local hooked = false
local function hookNew()
    if hooked then return end
    local ok = pcall(function()
        NotifyOnNewObject("/Script/Maine.StorageBuilding", function(b) pcall(applyChest, b) end)
        NotifyOnNewObject("/Script/Maine.TypeRestrictedStorageBuilding", function(b) pcall(applyPallet, b) end)
    end)
    hooked = ok
    if ok then log("watching new chests and pallets") end
end

---------------------------------------------------------------------------
-- Logs and planks in the backpack
-- An item is carried on the shoulders when its row in the item tables has a hauling count. With the count
-- at 0 the game treats it as a normal item: it goes into the backpack and stacks like any resource.
-- The game keeps the item rows in several tables (Table_AllItems is a composite with its own copies),
-- so every item table is changed.
---------------------------------------------------------------------------
local HAUL_SOCKETS = { [3] = "grass", [4] = "log" } -- ESocketName: Grass (planks), Log (logs, stems)
local Haul = { tables = nil, game = {}, reported = false }

-- the item tables; found again whenever the number of loaded tables changes
local function itemTables()
    local all = FindAllOf("DataTable") or {}
    if Haul.tables and Haul.count == #all then return Haul.tables, false end
    local list = {}
    for _, dt in ipairs(all) do
        local ok, name = pcall(function() return dt:GetRowStruct():GetFName():ToString() end)
        if ok and name and name:match("ItemData$") then list[#list + 1] = dt end
    end
    local grew = not Haul.tables or #list ~= #Haul.tables
    if grew and #list > 0 then
        local names = {}
        for _, dt in ipairs(list) do
            local ok, n = pcall(function() return dt:GetFName():ToString() .. "(" .. dt:GetRowStruct():GetFName():ToString() .. ")" end)
            names[#names + 1] = ok and n or "?"
        end
        log("item tables: %s", table.concat(names, " "))
    end
    Haul.tables, Haul.count = list, #all
    return list, grew
end

local function applyHaul()
    local on = Config.Enabled and Config.NoHaulOn
    local tables, grew = itemTables()
    if #tables == 0 then return false end
    if not grew and Haul.lastOn == on then return true end -- nothing new to do
    Haul.lastOn = on
    local names, changedRows = {}, 0
    for ti, dt in ipairs(tables) do
        pcall(function()
            dt:ForEachRow(function(rowName, row)
                local key = ti .. ":" .. tostring(rowName)
                local ok, count, socket = pcall(function()
                    return row.HaulingData.MaxHaulCount, row.HaulingData.HaulingSocket
                end)
                if not ok or type(count) ~= "number" then return end
                local game = Haul.game[key]
                if game == nil then
                    if count <= 0 or not HAUL_SOCKETS[socket] then return end
                    game = count
                    Haul.game[key] = game
                    names[#names + 1] = tostring(rowName)
                end
                local target = on and 0 or game
                if count ~= target then
                    pcall(function() row.HaulingData.MaxHaulCount = target end)
                    changedRows = changedRows + 1
                end
            end)
        end)
    end
    if not Haul.reported and #names > 0 then
        Haul.reported = true
        log("carried items found in %d table(s): %s", #tables, table.concat(names, " "))
    end
    if changedRows > 0 then log("%d item rows %s", changedRows, on and "now go in the backpack" or "carried again") end
    return true
end

local haulDone = false
local function applyHaulEarly()
    if haulDone then return end
    haulDone = applyHaul()
end

---------------------------------------------------------------------------
-- Loop
---------------------------------------------------------------------------
hookNew()
local lastScan = -1000
local busy = false
LoopAsync(1000, function()
    if busy then return false end
    busy = true
    ExecuteInGameThread(function()
        local ok, err = pcall(function()
            readConfig()
            hookNew()
            applyStacksEarly()
            applyHaulEarly()
            local now = os.time()
            if changed or now - lastScan >= SCAN_SECONDS then
                changed = false
                lastScan = now
                applyStacks()
                applyStorage()
                if haulDone then applyHaul() end
            end
        end)
        if not ok then log("error: %s", tostring(err)) end
        busy = false
    end)
    return false
end)

log("v%s loaded - settings %s", VERSION, CONFIG_FILE)

PackName = "Cooking Starter Kit"
PackKey = ""
PackItems = {4562, 4564, 4568, 4570, 4572, 4676, 4578, 4582, 4586, 4588, 4602, 4618, 4666, 4672, 4766, 822, 868, 874, 956, 962}
DropX = -1
DropY = -1
BuyWait = 1200
DropWait = 500
RetryWait = 5000

if type(SetFPSLimit) == "function" then pcall(SetFPSLimit, 30) end

DetectedPackKey = nil
DetectedPackName = nil
StoreRequested = false
ScriptRunning = true

function Log(x)
    pcall(LogToConsole, "`9[EPSHAX]`1 " .. tostring(x))
end

function TextOverlay(text)
    pcall(SendVariantList, {[0] = "OnTextOverlay", [1] = tostring(text)})
end

function InWorld()
    local ok, w = pcall(GetWorld)
    return ok and w ~= nil
end

function InNamedWorld(name)
    if not name or name == "" then return true end
    local ok, w = pcall(GetWorld)
    if not ok or not w then return false end
    local cur = tostring(w.name or "")
    if cur == "" then return false end
    return cur:upper() == tostring(name):upper()
end

function SafeSend(t, str)
    if not InWorld() then return false end
    return pcall(SendPacket, t, str)
end

function SleepStop(ms)
    local left = ms
    while left > 0 and ScriptRunning do
        local step = left > 250 and 250 or left
        Sleep(step)
        left = left - step
    end
    return ScriptRunning
end

function GetLocalSafe()
    local ok, me = pcall(GetLocal)
    if ok and me then return me end
    return nil
end

function TelePath(tx, ty)
    if not InWorld() or not ScriptRunning then return end
    local okW, w = pcall(GetWorld)
    if okW and w then
        local wx = tonumber(w.width) or 0
        local wy = tonumber(w.height) or 0
        if wx > 0 then tx = math.max(0, math.min(wx - 1, tx)) end
        if wy > 0 then ty = math.max(0, math.min(wy - 1, ty)) end
    end
    local me = GetLocalSafe()
    if not me or not me.pos then return end
    local px = math.floor(me.pos.x / 32)
    local py = math.floor(me.pos.y / 32)
    if px == tx and py == ty then return end
    if type(SetLocalPos) == "function" then
        pcall(SetLocalPos, tx * 32, ty * 32)
        Sleep(100)
        return
    end
    if type(SendPacketRaw) == "function" then
        pcall(SendPacketRaw, false, { type = 3, state = 1, value = 0, px = tx, py = ty, x = tx * 32, y = ty * 32 })
    end
    if me.netid then
        pcall(SendVariantList, { [0] = "OnSetPos", [1] = { x = tx * 32, y = ty * 32 } }, me.netid)
    end
    Sleep(150)
end

function InvMap()
    local map = {}
    local ok, list = pcall(GetInventory)
    if ok and type(list) == "table" then
        for _, item in pairs(list) do
            if type(item) == "table" then
                local id = tonumber(item.id)
                local amount = tonumber(item.amount or item.count) or 0
                if id and amount > 0 then
                    map[id] = (map[id] or 0) + amount
                end
            end
        end
    end
    return map
end

function inv(id)
    return InvMap()[tonumber(id)] or 0
end

function DiffGained(before, after)
    local gained = {}
    for id, amount in pairs(after) do
        local diff = amount - (before[id] or 0)
        if diff > 0 then
            gained[#gained + 1] = { id = id, amount = diff }
        end
    end
    table.sort(gained, function(a, b) return a.id < b.id end)
    return gained
end

function ValidateConfig()
    local missing = {}
    if tonumber(DropX) == nil or tonumber(DropY) == nil or tonumber(DropX) < 0 or tonumber(DropY) < 0 then
        missing[#missing + 1] = "DropX and DropY"
    end
    if #missing > 0 then
        local msg = "Please set: " .. table.concat(missing, ", ")
        Log("`4" .. msg)
        TextOverlay("`4" .. msg)
        return false
    end
    return true
end

function CleanName(text)
    text = tostring(text or "")
    text = text:gsub("`.", "")
    text = text:gsub("<[^>]->", "")
    return text
end

function ParseStore(text)
    local search = tostring(PackName or "Cooking Starter Kit"):lower()
    for line in tostring(text or ""):gmatch("[^\n]+") do
        local key, name = line:match("^add_button|([^|]+)|([^|]+)|")
        if not key then
            key, name = line:match("^add_button_with_icon|([^|]+)|([^|]+)|")
        end
        if key and name then
            local clean = CleanName(name)
            local lname = clean:lower()
            if lname:find(search, 1, true) or (search:find("cooking", 1, true) and lname:find("cooking", 1, true) and lname:find("kit", 1, true)) then
                DetectedPackKey = key
                DetectedPackName = clean
                Log("Found store item: " .. clean .. " | key: " .. tostring(key))
            end
        end
    end
end

function onvariant(var)
    local ok, err = pcall(function()
        if type(var) ~= "table" then return end
        local ev = tostring(var[0] or ""):lower()
        if ev == "onstorerequest" then
            for i = 1, #var do
                if type(var[i]) == "string" then ParseStore(var[i]) end
            end
        end
    end)
    if not ok then
        Log("`4OnVariant error: " .. tostring(err))
    end
end

function RequestStoreList()
    SafeSend(2, "action|store\nlocation|bottommenu")
    Sleep(700)
    if DetectedPackKey then return end
    SafeSend(2, "action|storenavigate\nitem|itempack\nselection|\n")
    Sleep(700)
    if DetectedPackKey then return end
    SafeSend(2, "action|buy\nitem|itempack")
    Sleep(700)
    if DetectedPackKey then return end
    SafeSend(2, "action|storenavigate\nitem|main\nselection|\n")
    Sleep(700)
end

function FindPackKey()
    if PackKey and tostring(PackKey) ~= "" then return tostring(PackKey) end
    if DetectedPackKey then return DetectedPackKey end
    if not StoreRequested then
        StoreRequested = true
        RequestStoreList()
    end
    return DetectedPackKey or "buy_cookingpack"
end

function SendDrop(id, amount)
    SafeSend(2, "action|dialog_return\ndialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. amount)
end

function DropOne(id, amount)
    local left = tonumber(amount) or 0
    local guard = 0
    while ScriptRunning and InWorld() and left > 0 and guard < 40 do
        guard = guard + 1
        local have = inv(id)
        if have <= 0 then break end
        local chunk = math.min(left, have, 200)
        if chunk <= 0 then break end
        SendDrop(id, chunk)
        Sleep(DropWait)
        local after = inv(id)
        if after >= have then
            Log(("`4Drop failed for item %d."):format(id))
            return false
        end
        left = left - (have - after)
    end
    return left <= 0
end

function DropGained(gained)
    if #gained == 0 then return false end
    Log(("Dropping %d item type(s) at X:%d Y:%d"):format(#gained, DropX, DropY))
    TelePath(DropX, DropY)
    Sleep(600)
    local allDropped = true
    for _, g in ipairs(gained) do
        Log(("Dropping item %d x%d"):format(g.id, g.amount))
        if not DropOne(g.id, g.amount) then allDropped = false end
    end
    TelePath(DropX + 2, DropY)
    Sleep(300)
    return allDropped
end

function BuyAndDrop()
    local key = FindPackKey()
    if not key then
        Log("`4" .. tostring(PackName) .. " not found in store. Open the store and check the item name, or set PackKey.")
        return false
    end
    local before = InvMap()
    SafeSend(2, "action|buy\nitem|" .. key)
    Sleep(BuyWait)
    local after = InvMap()
    local gained = DiffGained(before, after)
    if #gained > 0 then
        if not DetectedPackKey then DetectedPackKey = key end
        local names = {}
        for _, g in ipairs(gained) do
            names[#names + 1] = tostring(g.id) .. "x" .. tostring(g.amount)
        end
        Log("Bought " .. tostring(DetectedPackName or PackName) .. " | Got: " .. table.concat(names, ", "))
        return true
    end
    Log("`eBuy failed. Dropping all cooking pack items...")
    local all = {}
    for _, id in ipairs(PackItems or {}) do
        local have = inv(id)
        if have > 0 then
            all[#all + 1] = { id = id, amount = have }
        end
    end
    if #all == 0 then
        Log("`4Buy failed and no cooking pack items to drop. Check your gems or PackKey.")
        return false
    end
    DropGained(all)
    return true
end

function Start()
    if not InWorld() then
        Log("`4Please enter a world before starting AUTO COOKING PACK!")
        TextOverlay("`4Please enter a world before starting AUTO COOKING PACK!")
        ScriptRunning = false
        return
    end
    if not ValidateConfig() then
        ScriptRunning = false
        return
    end
    local okW, w = pcall(GetWorld)
    WorldName = (okW and w and w.name) or nil
    Log(("Starting AUTO COOKING PACK | World: %s | Drop: %d,%d"):format(tostring(WorldName), DropX, DropY))
    pcall(AddHook, "OnVariant", "cookingpack_store", onvariant)
    local lastWarn = 0
    while ScriptRunning do
        if not InWorld() then
            local now = os.time()
            if now - lastWarn >= 30 then
                lastWarn = now
                Log("`4Not in world. Waiting...")
            end
            Sleep(1000)
        else
            local okBuy, didWork = pcall(BuyAndDrop)
            if not okBuy then
                Log("`4Buy error: " .. tostring(didWork))
                SleepStop(RetryWait)
            elseif didWork then
                SleepStop(200)
            else
                SleepStop(RetryWait)
            end
        end
    end
end

local okStart, errStart = pcall(Start)
if not okStart then
    Log("`4Start error: " .. tostring(errStart))
end

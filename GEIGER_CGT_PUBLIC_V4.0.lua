SaveWorld = ""
GeigerWorlds = { "" }
DropX = -1
DropY = -1
TakeGeigerX = -1
TakeGeigerY = -1
DeadDropX = -1
DeadDropY = -1
GeigerID = 2204
DeadGeigerID = 2286
SignalWait = 4200
SettleWait = 600
MaxSteps = 80
GreenRadius = 6
RechargeWait = 30
DropWait = 500
RetryWait = 5000
TeleStepWait = 120
WebhookEnabled = true
WebhookUrl = ""

if type(SetFPSLimit) == "function" then pcall(SetFPSLimit, 30) end

ScriptRunning = true
Signal = nil
SignalSeq = 0
GreenRepeat = nil
Loot = nil
LootFull = false
GeigerWorldIndex = 1
GeigerActive = false
Irradiated = false

function Log(x)
    pcall(LogToConsole, "`9[EPSHAX]`1 " .. tostring(x))
end

local function esc(s)
    s = tostring(s or "")
    s = s:gsub("\\", "\\\\")
    s = s:gsub('"', '\\"')
    s = s:gsub("\n", "\\n")
    s = s:gsub("\r", "")
    s = s:gsub("\t", "\\t")
    return s
end

local function SafeNick()
    if type(GetLocal) ~= "function" then return "Unknown" end
    local ok, l = pcall(GetLocal)
    if not ok or not l or not l.name then return "Unknown" end
    local n = tostring(l.name):gsub("`%S", "")
    return n:match("%S+") or "Unknown"
end

local function WebhookPostLegacy(url, data)
    local ok = pcall(MakeRequest, url, "POST",
        {["Content-Type"] = "application/json"}, data)
    if ok then return true end
    local ok2 = pcall(MakeRequest, url, "POST",
        {["Content-Type"] = "application/json"}, data, 8000)
    if ok2 then return true end
    return false
end

local function WebhookPostNew(url, data)
    local ok = pcall(MakeRequest, url,
        {["Content-Type"] = "application/json"}, data,
        {method = "POST", timeout = 8, follow = true})
    return ok
end

function SendWebhook(url, data)
    if not url or url == "" or not data then return false end
    if type(MakeRequest) == "function" then
        if WebhookPostLegacy(url, data) then return true end
        if WebhookPostNew(url, data) then return true end
        Log("`4Webhook MakeRequest failed.")
    end
    if type(Http) == "table" and type(Http.Post) == "function" then
        local ok = pcall(Http.Post, url, data,
            {["Content-Type"] = "application/json"})
        if ok then return true end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok = pcall(syn.request, {
            Url = url, Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = data
        })
        if ok then return true end
    end
    return false
end

local function BuildBaseEmbed(title, color, fields, footerText)
    local parts = {}
    for _, f in ipairs(fields) do
        parts[#parts + 1] = string.format(
            '{"name":"%s","value":"%s","inline":%s}',
            esc(f.name), esc(f.value), f.inline and "true" or "false"
        )
    end
    local colorPart = ""
    if color ~= nil then
        colorPart = '"color":' .. tostring(tonumber(color) or 0) .. ','
    end
    return '{"embeds":[{'
        .. '"title":"' .. esc(title) .. '",'
        .. colorPart
        .. '"fields":[' .. table.concat(parts, ",") .. '],'
        .. '"footer":{"text":"' .. esc(footerText or "") .. '"}'
        .. ',"thumbnail":{"url":"https://raw.githubusercontent.com/RhnEpshuggerson/epshax-script/main/tenor.png"}'
        .. '}]}'
end

function GeigerWebhook(title, color, fields)
    pcall(function()
        if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" then return end
        SendWebhook(WebhookUrl, BuildBaseEmbed(title, color or 3066993, fields, "Script Made By epshax (Creative Growtopia)"))
    end)
end

function InWorld()
    local ok, w = pcall(GetWorld)
    return ok and w ~= nil
end

function WorldName()
    local ok, w = pcall(GetWorld)
    if ok and w and w.name then return tostring(w.name) end
    return ""
end

function InNamedWorld(name)
    if not name or name == "" then return false end
    return WorldName():upper() == tostring(name):upper()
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

function TileDebug(x, y)
    if type(GetTile) ~= "function" then return "GetTile missing" end
    local ok, t = pcall(GetTile, x, y)
    if not ok then return "GetTile error" end
    if type(t) ~= "table" then return "tile=" .. type(t) end
    return ("fg=%s collidable=%s bg=%s coltype=%s"):format(tostring(t.fg), tostring(t.collidable), tostring(t.bg), tostring(t.coltype))
end

function NeighborTileDebug(x, y)
    local parts = {}
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local nx, ny = x + d[1], y + d[2]
        parts[#parts + 1] = ("%d,%d[%s]"):format(nx, ny, TileDebug(nx, ny))
    end
    return table.concat(parts, " | ")
end

function IsWalkable(x, y, cache, relaxed)
    local w, h = GetWorldSizeSafe()
    if x < 0 or y < 0 or x >= w or y >= h then return false end
    local k = y * 4096 + x
    if cache and cache[k] ~= nil then return cache[k] end
    local res = nil
    if type(GetTile) == "function" then
        local okT, t = pcall(GetTile, x, y)
        if not okT or type(t) ~= "table" then
            res = true
        else
            local fg = tonumber(t.fg) or 0
            if fg == 0 then
                res = true
            else
                local ct = tonumber(t.coltype)
                local col = t.collidable
                if ct == 2 or ct == 5 then
                    res = true
                elseif col == false or col == 0 then
                    res = true
                elseif col == true or col == 1 then
                    res = false
                else
                    res = false
                end
            end
        end
    elseif type(CheckPath) == "function" then
        local ok, r = pcall(CheckPath, x, y)
        if ok then res = r and true or false else res = true end
    else
        res = true
    end
    if not res and relaxed and type(CheckPath) == "function" then
        local ok, r = pcall(CheckPath, x, y)
        if ok and r then res = true end
    end
    if cache then cache[k] = res end
    return res
end

function FindNearWalkTile(tx, ty, cache, sx, sy, relaxed)
    local best, bestd, bests = nil, nil, nil
    for r = 1, 8 do
        for dy = -r, r do
            for dx = -r, r do
                if math.max(math.abs(dx), math.abs(dy)) == r then
                    local nx, ny = tx + dx, ty + dy
                    if IsWalkable(nx, ny, cache, relaxed) then
                        local d = dx * dx + dy * dy
                        local ds = (nx - sx) * (nx - sx) + (ny - sy) * (ny - sy)
                        if not bestd or d < bestd or (d == bestd and ds < bests) then
                            best = { x = nx, y = ny }
                            bestd = d
                            bests = ds
                        end
                    end
                end
            end
        end
        if best then return best end
    end
    return nil
end

function FindWalkPath(sx, sy, tx, ty, relaxed)
    local cache = {}
    if not IsWalkable(tx, ty, cache, relaxed) then
        local alt = FindNearWalkTile(tx, ty, cache, sx, sy, relaxed)
        if not alt then return nil end
        tx, ty = alt.x, alt.y
    end
    if sx == tx and sy == ty then return {} end
    local w, h = GetWorldSizeSafe()
    local function key(x, y) return y * 4096 + x end
    local prev = {}
    local qx, qy = { sx }, { sy }
    prev[key(sx, sy)] = false
    local head = 1
    local found = false
    local expanded = 0
    local dirs = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
    while head <= #qx and expanded < 40000 do
        local cx, cy = qx[head], qy[head]
        head = head + 1
        expanded = expanded + 1
        if cx == tx and cy == ty then
            found = true
            break
        end
        for _, d in ipairs(dirs) do
            local nx, ny = cx + d[1], cy + d[2]
            if nx >= 0 and ny >= 0 and nx < w and ny < h then
                local nk = key(nx, ny)
                if prev[nk] == nil and IsWalkable(nx, ny, cache, relaxed) then
                    prev[nk] = key(cx, cy)
                    qx[#qx + 1] = nx
                    qy[#qy + 1] = ny
                end
            end
        end
    end
    if not found then return nil end
    local rev = {}
    local cx, cy = tx, ty
    local start = key(sx, sy)
    while not (cx == sx and cy == sy) do
        rev[#rev + 1] = { x = cx, y = cy }
        local pk = prev[key(cx, cy)]
        if not pk then break end
        cx = pk % 4096
        cy = math.floor(pk / 4096)
    end
    local path = {}
    for i = #rev, 1, -1 do
        path[#path + 1] = rev[i]
    end
    return path
end

function TelePath(tx, ty)
    if not InWorld() or not ScriptRunning then return false end
    local okW, w = pcall(GetWorld)
    if okW and w then
        local wx = tonumber(w.width) or 0
        local wy = tonumber(w.height) or 0
        if wx > 0 then tx = math.max(0, math.min(wx - 1, tx)) end
        if wy > 0 then ty = math.max(0, math.min(wy - 1, ty)) end
    end
    local me = GetLocalSafe()
    if not me or not me.pos then return false end
    local px = math.floor(me.pos.x / 32)
    local py = math.floor(me.pos.y / 32)
    if px == tx and py == ty then return true end
    local path = FindWalkPath(px, py, tx, ty)
    if not path then path = FindWalkPath(px, py, tx, ty, true) end
    if not path then
        Log(("`4No walk path to X:%d Y:%d"):format(tx, ty))
        Log(("Tile debug | from X:%d Y:%d | %s"):format(px, py, TileDebug(px, py)))
        Log(("Tile debug | to X:%d Y:%d | %s"):format(tx, ty, TileDebug(tx, ty)))
        Log(("Tile debug | around from | %s"):format(NeighborTileDebug(px, py)))
        return false
    end
    for _, step in ipairs(path) do
        if not ScriptRunning or not InWorld() then break end
        px = step.x
        py = step.y
        if type(SetLocalPos) == "function" then
            pcall(SetLocalPos, px * 32, py * 32)
        else
            if type(SendPacketRaw) == "function" then
                pcall(SendPacketRaw, false, { type = 3, state = 1, value = 0, px = px, py = py, x = px * 32, y = py * 32 })
            end
            if me.netid then
                pcall(SendVariantList, { [0] = "OnSetPos", [1] = { x = px * 32, y = py * 32 } }, me.netid)
            end
        end
        Sleep(TeleStepWait or 120)
    end
    return true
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

function GetObjects()
    local list = {}
    if type(Client) == "table" and type(Client.GetObjects) == "function" then
        local ok, objs = pcall(Client.GetObjects)
        if ok and type(objs) == "table" then
            for _, o in ipairs(objs) do
                if type(o) == "table" then
                    local id = tonumber(o.id)
                    local ox = tonumber(o.x or (o.pos and o.pos.x))
                    local oy = tonumber(o.y or (o.pos and o.pos.y))
                    if id and ox and oy then
                        list[#list + 1] = {
                            id = id,
                            x = ox,
                            y = oy,
                            oid = tonumber(o.oid) or 0,
                            amount = tonumber(o.amount) or 0
                        }
                    end
                end
            end
        end
    end
    return list
end

function CollectObject(o)
    if type(SendPacketRaw) == "function" then
        pcall(SendPacketRaw, false, { type = 11, x = o.x, y = o.y, value = o.oid })
    end
end

function CollectNearby(radius)
    local me = GetLocalSafe()
    if not me or not me.pos then return end
    local mx = math.floor(me.pos.x / 32)
    local my = math.floor(me.pos.y / 32)
    for _, o in ipairs(GetObjects()) do
        local ox = math.floor(o.x / 32)
        local oy = math.floor(o.y / 32)
        if math.abs(ox - mx) <= radius and math.abs(oy - my) <= radius then
            CollectObject(o)
        end
    end
end

function EquipGeiger(id)
    if type(SendPacketRaw) == "function" then
        pcall(SendPacketRaw, false, { type = 10, value = id or GeigerID })
    end
end

function EquipGeigerWait(waitMs)
    if inv(GeigerID) < 1 then return false end
    if GeigerActive then return true end
    GeigerActive = false
    EquipGeiger(GeigerID)
    local waited = 0
    while waited < (waitMs or 3000) and ScriptRunning and InWorld() do
        if GeigerActive then return true end
        SleepStop(150)
        waited = waited + 150
    end
    return GeigerActive
end

function SendDrop(id, amount)
    SafeSend(2, "action|dialog_return\ndialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. amount)
end

function DropItem(id, amount)
    local left = tonumber(amount) or 0
    local guard = 0
    while ScriptRunning and InWorld() and left > 0 and guard < 40 do
        guard = guard + 1
        local have = inv(id)
        if have <= 0 then break end
        local chunk = math.min(left, have, 200)
        if chunk <= 0 then break end
        SendDrop(id, chunk)
        SleepStop(DropWait)
        local after = inv(id)
        if after >= have then
            Log(("`4Drop failed for item %d."):format(id))
            return false
        end
        left = left - (have - after)
    end
    return left <= 0
end

function DropAtTile(tx, ty, id, amount, label)
    if amount <= 0 then return end
    TelePath(tx, ty)
    SleepStop(500)
    Log(("Dropping %s (item %d x%d) at X:%d Y:%d"):format(tostring(label or "item"), id, amount, tx, ty))
    DropItem(id, amount)
end

function GetWorldSizeSafe()
    local ok, w = pcall(GetWorld)
    if ok and w then
        return math.max(1, tonumber(w.width) or 100), math.max(1, tonumber(w.height) or 60)
    end
    return 100, 60
end

function ItemName(id)
    local ok, info = pcall(GetItemInfo, id)
    if ok and type(info) == "table" and info.name then return tostring(info.name) end
    return "item " .. tostring(id)
end

function LootText(loot)
    if not loot or #loot == 0 then return "none" end
    local parts = {}
    for _, g in ipairs(loot) do
        parts[#parts + 1] = ItemName(g.id) .. " x" .. tostring(g.amount)
    end
    return table.concat(parts, ", ")
end

function BuildLoot(hunt)
    local now = InvMap()
    local gained = {}
    for id, amt in pairs(now) do
        if id ~= GeigerID and id ~= DeadGeigerID then
            local diff = amt - (hunt.startInv[id] or 0)
            if diff > 0 then
                gained[#gained + 1] = { id = id, amount = diff }
            end
        end
    end
    table.sort(gained, function(a, b) return a.id < b.id end)
    return gained
end

function MergeLoot(gained)
    Loot = Loot or {}
    for _, g in ipairs(gained) do
        local found = false
        for _, e in ipairs(Loot) do
            if e.id == g.id then
                e.amount = e.amount + g.amount
                found = true
                break
            end
        end
        if not found then
            Loot[#Loot + 1] = { id = g.id, amount = g.amount }
        end
    end
    table.sort(Loot, function(a, b) return a.id < b.id end)
end

function LootMaxed()
    if not Loot then return false end
    for _, g in ipairs(Loot) do
        if (tonumber(g.amount) or 0) >= 200 then return true end
    end
    return false
end

function RoundTile(pixel, offset)
    local v = math.floor((pixel - offset) / 32 + 0.5)
    if v < 0 then v = 0 end
    return v
end

function HandlePacket(p)
    if type(p) ~= "table" then return end
    local pt = tonumber(p.type)
    if pt ~= 17 and pt ~= 36 then return end
    local ys = tonumber(p.yspeed)
    if not ys or math.abs(ys - 114) > 0.01 then return end
    local xs = tonumber(p.xspeed)
    if not xs then return end
    local area = math.floor(xs + 0.5)
    if area < 0 or area > 3 or math.abs(xs - area) > 0.01 then return end
    local px = tonumber(p.x)
    local py = tonumber(p.y)
    if not px or not py or px < 0 or py < 0 then return end
    local tx = RoundTile(px, 10)
    local ty = RoundTile(py, 17)
    local now = os.time()
    if area == 2 then
        if GreenRepeat and GreenRepeat.x == tx and GreenRepeat.y == ty and now - GreenRepeat.t <= 2 then
            GreenRepeat.count = GreenRepeat.count + 1
            GreenRepeat.t = now
        else
            GreenRepeat = { x = tx, y = ty, t = now, count = 1 }
        end
        if GreenRepeat.count >= 2 then area = 4 end
    else
        GreenRepeat = nil
    end
    SignalSeq = SignalSeq + 1
    Signal = { area = area, x = tx, y = ty, seq = SignalSeq }
end

function OnPacketSafe(p)
    pcall(HandlePacket, p)
    return false
end

function OnVariantSafe(var)
    pcall(function()
        if type(var) ~= "table" then return end
        local ev = tostring(var[0] or "")
        if ev ~= "OnConsoleMessage" and ev ~= "OnTalkBubble" then return end
        local text = tostring(var[1] or "")
        if text:find("You are detecting radiation", 1, true) then
            GeigerActive = true
            Irradiated = false
            Log("Geiger is active.")
        end
        if text:find("Geiger Counter removed", 1, true) then
            GeigerActive = false
            Irradiated = true
            Log("Geiger removed. Irradiated mod started.")
        end
        local low = text:lower()
        if low:find("item maxed", 1, true) or low:find("maxed out", 1, true) or low:find("inventory is full", 1, true) or low:find("backpack is full", 1, true) or low:find("no more room", 1, true) then
            if not LootFull then
                LootFull = true
                Log("Loot is maxed out. Going to SaveWorld.")
            end
        end
    end)
    return false
end

function WaitFreshSignal(baseline, timeoutMs)
    local waited = 0
    while waited < timeoutMs do
        local s = Signal
        if s and s.seq > baseline then return s end
        Sleep(100)
        waited = waited + 100
    end
    return nil
end

function InBand(d2, area)
    if area == 0 then return d2 >= 225 and d2 <= 900 end
    if area == 1 then return d2 > 56.25 and d2 <= 225 end
    if area == 2 then return d2 > 16 and d2 <= 56.25 end
    if area == 4 then return d2 <= 16 end
    return d2 > 900
end

function ResetCandidates(hunt)
    local w, h = GetWorldSizeSafe()
    local list = {}
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            list[#list + 1] = { x = x, y = y }
        end
    end
    hunt.candidates = list
    hunt.probed = {}
    hunt.green = nil
    hunt.borders = {}
end

function FilterCandidates(hunt, area, rx, ry)
    local kept = {}
    for _, p in ipairs(hunt.candidates) do
        local dx = p.x - rx
        local dy = p.y - ry
        if InBand(dx * dx + dy * dy, area) then
            kept[#kept + 1] = p
        end
    end
    return kept
end

function ApplyReading(hunt, area, rx, ry)
    local kept = FilterCandidates(hunt, area, rx, ry)
    if #kept == 0 then
        ResetCandidates(hunt)
        kept = FilterCandidates(hunt, area, rx, ry)
        if #kept == 0 then
            ResetCandidates(hunt)
            return
        end
    end
    hunt.candidates = kept
end

function ProbeKey(x, y)
    return y * 4096 + x
end

function BorderMiddle(hunt)
    local g = hunt.green
    if not g or not hunt.borders or #hunt.borders == 0 then return nil end
    local sx, sy = 0, 0
    for _, b in ipairs(hunt.borders) do
        sx = sx + (g.x + b.x) / 2
        sy = sy + (g.y + b.y) / 2
    end
    local n = #hunt.borders
    return sx / n, sy / n
end

function PickProbe(hunt)
    if #hunt.candidates == 0 then ResetCandidates(hunt) end
    local c = hunt.candidates
    local g = hunt.green
    local mx, my = BorderMiddle(hunt)
    if mx then
        local best, bestd = nil, nil
        for _, p in ipairs(c) do
            if not hunt.probed[ProbeKey(p.x, p.y)] then
                local dx = p.x - mx
                local dy = p.y - my
                local d = dx * dx + dy * dy
                if not bestd or d < bestd then
                    best = p
                    bestd = d
                end
            end
        end
        if best then return best.x, best.y end
    end
    if g then
        local rad = tonumber(GreenRadius) or 6
        local best, bestd = nil, nil
        for _, p in ipairs(c) do
            if not hunt.probed[ProbeKey(p.x, p.y)] then
                local dx = p.x - g.x
                local dy = p.y - g.y
                local d = dx * dx + dy * dy
                if d <= rad * rad and (not bestd or d < bestd) then
                    best = p
                    bestd = d
                end
            end
        end
        if best then return best.x, best.y end
        for _, p in ipairs(c) do
            if not hunt.probed[ProbeKey(p.x, p.y)] then
                local dx = p.x - g.x
                local dy = p.y - g.y
                local d = dx * dx + dy * dy
                if not bestd or d < bestd then
                    best = p
                    bestd = d
                end
            end
        end
        if best then return best.x, best.y end
    end
    local sx, sy = 0, 0
    for _, p in ipairs(c) do
        sx = sx + p.x
        sy = sy + p.y
    end
    local cx = math.floor(sx / #c + 0.5)
    local cy = math.floor(sy / #c + 0.5)
    local best, bestd = nil, nil
    for _, p in ipairs(c) do
        if not hunt.probed[ProbeKey(p.x, p.y)] then
            local dx = p.x - cx
            local dy = p.y - cy
            local d = dx * dx + dy * dy
            if not bestd or d < bestd then
                best = p
                bestd = d
            end
        end
    end
    if best then return best.x, best.y end
    ResetCandidates(hunt)
    return PickProbe(hunt)
end

function CheckFound(hunt)
    if inv(GeigerID) < hunt.startCharged then return true end
    if inv(DeadGeigerID) > hunt.startDead then return true end
    local now = InvMap()
    for id, amt in pairs(now) do
        if id ~= GeigerID and id ~= DeadGeigerID and amt > (hunt.startInv[id] or 0) then
            return true
        end
    end
    return false
end

function WaitPrize(hunt, ms)
    local waited = 0
    while waited < ms and ScriptRunning do
        if not InWorld() then return false end
        SleepStop(300)
        waited = waited + 300
        if CheckFound(hunt) then return true end
    end
    return false
end

function RunHunt()
    if inv(GeigerID) < 1 then return false end
    if not EquipGeigerWait(3000) then
        Log("`4Geiger is not active (Irradiated mod). Going to SaveWorld.")
        Irradiated = true
        return false
    end
    local hunt = { candidates = {}, probed = {}, borders = {}, steps = 0, noSignal = 0 }
    ResetCandidates(hunt)
    hunt.startCharged = inv(GeigerID)
    hunt.startDead = inv(DeadGeigerID)
    hunt.startInv = InvMap()
    local w, h = GetWorldSizeSafe()
    Log(("Hunt started | World: %s | Size: %dx%d"):format(WorldName(), w, h))
    while ScriptRunning and InWorld() do
        if not InNamedWorld(GeigerWorlds[GeigerWorldIndex]) then return false end
        if LootFull then return false end
        if CheckFound(hunt) then break end
        local px, py = PickProbe(hunt)
        hunt.probed[ProbeKey(px, py)] = true
        TelePath(px, py)
        SleepStop(SettleWait)
        if not InWorld() then return false end
        local baseline = SignalSeq
        local sig = WaitFreshSignal(baseline, SignalWait)
        if CheckFound(hunt) then break end
        if sig then
            hunt.noSignal = 0
            if sig.area == 3 then
                Log(("Prize signal at X:%d Y:%d. Waiting for prize..."):format(sig.x, sig.y))
                if not WaitPrize(hunt, 15000) then
                    TelePath(sig.x, sig.y)
                    SleepStop(1000)
                    if not WaitPrize(hunt, 10000) then
                        hunt.candidates = { { x = sig.x, y = sig.y } }
                    end
                end
            else
                if sig.area == 2 or sig.area == 4 then
                    hunt.green = { x = sig.x, y = sig.y }
                    Log(("Green signal saved at X:%d Y:%d. Testing around it..."):format(sig.x, sig.y))
                elseif sig.area == 1 then
                    hunt.borders[#hunt.borders + 1] = { x = sig.x, y = sig.y }
                    local mx, my = BorderMiddle(hunt)
                    if mx then
                        Log(("Yellow border saved at X:%d Y:%d | Middle with green: X:%d Y:%d"):format(sig.x, sig.y, math.floor(mx + 0.5), math.floor(my + 0.5)))
                    else
                        Log(("Yellow border saved at X:%d Y:%d"):format(sig.x, sig.y))
                    end
                end
                ApplyReading(hunt, sig.area, sig.x, sig.y)
            end
        else
            hunt.noSignal = hunt.noSignal + 1
            Log(("No signal at X:%d Y:%d | Candidates: %d"):format(px, py, #hunt.candidates))
            if hunt.noSignal >= 3 then
                hunt.noSignal = 0
                Log("No signal. Re-equip geiger and restart search.")
                ResetCandidates(hunt)
                if not EquipGeigerWait(3000) then
                    Log("`4Geiger is not active (Irradiated mod). Going to SaveWorld.")
                    Irradiated = true
                    return false
                end
            else
                ApplyReading(hunt, nil, px, py)
            end
        end
        hunt.steps = hunt.steps + 1
        if hunt.steps >= MaxSteps then
            if CheckFound(hunt) then break end
            Log("Hunt step limit reached. Restarting...")
            return false
        end
    end
    Irradiated = true
    GeigerActive = false
    if not ScriptRunning or not InWorld() then return false end
    CollectNearby(2)
    SleepStop(500)
    CollectNearby(2)
    MergeLoot(BuildLoot(hunt))
    Log("Prize found | Loot: " .. LootText(Loot))
    GeigerWebhook("GEIGER PRIZE", 3066993, {
        {name = "Account", value = SafeNick(), inline = true},
        {name = "World", value = WorldName(), inline = true},
        {name = "Loot", value = LootText(Loot), inline = false},
    })
    return true
end

function DeadDropTile()
    if tonumber(DeadDropX) and tonumber(DeadDropY) and DeadDropX >= 0 and DeadDropY >= 0 then
        return DeadDropX, DeadDropY
    end
    return DropX, DropY
end

function TakeGeigerTile()
    if tonumber(TakeGeigerX) and tonumber(TakeGeigerY) and TakeGeigerX >= 0 and TakeGeigerY >= 0 then
        return TakeGeigerX, TakeGeigerY
    end
    return nil, nil
end

function FindGeigerObject()
    local best, bestd = nil, nil
    local mx, my = 0, 0
    local tx, ty = TakeGeigerTile()
    if tx then
        mx, my = tx, ty
    else
        local me = GetLocalSafe()
        if me and me.pos then
            mx = math.floor(me.pos.x / 32)
            my = math.floor(me.pos.y / 32)
        end
    end
    for _, o in ipairs(GetObjects()) do
        if o.id == GeigerID then
            local ox = math.floor(o.x / 32)
            local oy = math.floor(o.y / 32)
            local dx = ox - mx
            local dy = oy - my
            local d = dx * dx + dy * dy
            if (not tx or d <= 4) and (not bestd or d < bestd) then
                best = o
                bestd = d
            end
        end
    end
    return best
end

function TakeGeigerFromFloor()
    local o = nil
    local looked = 0
    while looked < 5000 and ScriptRunning and InWorld() do
        o = FindGeigerObject()
        if o then break end
        SleepStop(500)
        looked = looked + 500
    end
    if not o then return false end
    local gtx, gty = TakeGeigerTile()
    local tx = gtx or math.floor(o.x / 32)
    local ty = gty or math.floor(o.y / 32)
    Log(("Taking geiger at X:%d Y:%d"):format(tx, ty))
    TelePath(tx, ty)
    SleepStop(400)
    local waited = 0
    while waited < 8000 and ScriptRunning do
        if inv(GeigerID) > 0 then return true end
        CollectObject(o)
        SleepStop(400)
        waited = waited + 400
    end
    return inv(GeigerID) > 0
end

function SaveWorldStep()
    if Loot and #Loot > 0 then
        TelePath(DropX, DropY)
        SleepStop(500)
        Log(("Dropping %d item type(s) at X:%d Y:%d"):format(#Loot, DropX, DropY))
        local failed = {}
        for _, g in ipairs(Loot) do
            Log(("Dropping %s x%d"):format(ItemName(g.id), g.amount))
            if not DropItem(g.id, g.amount) then
                local left = inv(g.id)
                if left > 0 then failed[#failed + 1] = { id = g.id, amount = left } end
            end
        end
        if #failed > 0 then Loot = failed else Loot = nil end
    end
    if not Loot or #Loot == 0 then
        LootFull = false
    else
        local fields = {
            {name = "Account", value = SafeNick(), inline = true},
            {name = "World", value = WorldName(), inline = true},
            {name = "Drop", value = tostring(DropX) .. ", " .. tostring(DropY), inline = false},
            {name = "Left", value = LootText(Loot), inline = false},
        }
        GeigerWebhook("GEIGER LOOT DROPPED", 3066993, fields)
    end
    if inv(GeigerID) >= 1 and inv(DeadGeigerID) >= 1 then
        local ddx, ddy = DeadDropTile()
        DropAtTile(ddx, ddy, DeadGeigerID, inv(DeadGeigerID), ItemName(DeadGeigerID))
    end
    if inv(GeigerID) >= 1 then
        if not Irradiated then return "HUNT" end
        if EquipGeigerWait(3000) then return "HUNT" end
        Log("Waiting for Irradiated mod to end...")
        SleepStop(RechargeWait * 1000)
        return "WAIT"
    end
    if TakeGeigerFromFloor() then
        return "HUNT"
    end
    if inv(DeadGeigerID) >= 1 then
        Log("Waiting for Dead Geiger Counter to charge...")
        EquipGeiger(DeadGeigerID)
        local waited = 0
        while ScriptRunning and InWorld() and inv(GeigerID) < 1 and waited < 2400 do
            if not InNamedWorld(SaveWorld) then return "WAIT" end
            SleepStop(RechargeWait * 1000)
            waited = waited + RechargeWait
            if inv(GeigerID) < 1 and inv(DeadGeigerID) >= 1 then
                EquipGeiger(DeadGeigerID)
            end
        end
        return "WAIT"
    end
    Log("`4No Geiger Counter in SaveWorld. Waiting...")
    SleepStop(10000)
    return "WAIT"
end

function GoToWorld(name, timeoutMs)
    if not name or name == "" then return false end
    for _ = 1, 3 do
        if InNamedWorld(name) then return true end
        Log("Joining " .. tostring(name))
        SafeSend(3, "action|join_request\nname|" .. tostring(name) .. "\n|\ninvitedWorld|0")
        local waited = 0
        while waited < (timeoutMs or 15000) and ScriptRunning do
            if InNamedWorld(name) then
                local waitLoad = 0
                while waitLoad < 3000 and ScriptRunning do
                    local me = GetLocalSafe()
                    if me and me.pos then break end
                    SleepStop(250)
                    waitLoad = waitLoad + 250
                end
                SleepStop(800)
                return true
            end
            SleepStop(500)
            waited = waited + 500
        end
    end
    return InNamedWorld(name)
end

function ValidateConfig()
    local missing = {}
    if not SaveWorld or SaveWorld == "" then missing[#missing + 1] = "SaveWorld" end
    if type(GeigerWorlds) ~= "table" or #GeigerWorlds == 0 or GeigerWorlds[1] == "" then
        missing[#missing + 1] = "GeigerWorlds"
    end
    if tonumber(DropX) == nil or tonumber(DropY) == nil or DropX < 0 or DropY < 0 then
        missing[#missing + 1] = "DropX and DropY"
    end
    if #missing > 0 then
        Log("`4Please set: " .. table.concat(missing, ", "))
        return false
    end
    return true
end

function Start()
    if not InWorld() then
        Log("`4Please enter a world before starting GEIGER!")
        return
    end
    if not ValidateConfig() then return end
    pcall(AddHook, "ProcessTankUpdatePacket", "geiger_signal", OnPacketSafe)
    pcall(AddHook, "OnVariant", "geiger_console", OnVariantSafe)
    Log(("GEIGER started | SaveWorld: %s | Worlds: %s | Drop: %d,%d"):format(SaveWorld, table.concat(GeigerWorlds, ", "), DropX, DropY))
    GeigerWebhook("GEIGER STARTED", 3447003, {
        {name = "Account", value = SafeNick(), inline = true},
        {name = "World", value = WorldName(), inline = true},
        {name = "Save World", value = tostring(SaveWorld), inline = false},
        {name = "Geiger World", value = tostring(GeigerWorlds[1] or ""), inline = true},
        {name = "Drop", value = tostring(DropX) .. ", " .. tostring(DropY), inline = true},
    })
    while ScriptRunning do
        if not InWorld() then
            SleepStop(1000)
        else
            local cur = WorldName()
            if string.upper(cur) == string.upper(SaveWorld) then
                local state = SaveWorldStep()
                if state == "HUNT" then
                    local gw = GeigerWorlds[GeigerWorldIndex]
                    if gw and gw ~= "" and not GoToWorld(gw) then
                        Log("`4Cannot join " .. tostring(gw))
                        SleepStop(RetryWait)
                    end
                end
            else
                local gw = GeigerWorlds[GeigerWorldIndex]
                if not gw or gw == "" then
                    SleepStop(1000)
                elseif string.upper(cur) ~= string.upper(gw) then
                    if not GoToWorld(gw) then
                        Log("`4Cannot join " .. tostring(gw))
                        SleepStop(RetryWait)
                    end
                elseif inv(GeigerID) < 1 or LootFull or LootMaxed() or Irradiated then
                    if not GoToWorld(SaveWorld) then SleepStop(RetryWait) end
                else
                    local found = RunHunt()
                    if found then
                        if inv(GeigerID) >= 1 and not LootFull and not LootMaxed() and not Irradiated then
                            Log("Geiger still charged. Staying in geiger world.")
                        else
                            if not GoToWorld(SaveWorld) then
                                Log("`4Cannot join " .. tostring(SaveWorld))
                                SleepStop(RetryWait)
                            end
                        end
                    end
                end
            end
        end
    end
end

EPS_MENU_ON = true
EPS_START = false
EPS_RUNNING = false
EPS_RAN = false
EPS_LAST_STATUS = ""
EPS_ACTION = nil
EPS_CONFIG_DIRTY = false
EPS_HAS_UI = type(UI) == "table" and type(UI.Window) == "function" and type(UI.BeginTabBar) == "function"

function EPS_Set(id, props)
    if type(UI) ~= "table" or type(UI.Set) ~= "function" then return false end
    return pcall(UI.Set, id, props)
end

function EPS_Here()
    local ok, me = pcall(GetLocal)
    if ok and me and me.pos then
        return math.floor(me.pos.x / 32), math.floor(me.pos.y / 32)
    end
    return nil, nil
end

function EPS_StepText(st)
    return st.label .. ": " .. tostring(st.get())
end

function EPS_PosText(p)
    return p.label .. ": " .. p.get()
end

function EPS_Find(list, id)
    for _, e in ipairs(list) do
        if e.id == id then return e end
    end
    return nil
end

function EPS_AddMenuHook()
    if EPS_HAS_UI and type(AddHook) == "function" then
        pcall(AddHook, "OnUI", "epshaxgeigermenu", EPS_MenuHook)
    end
end

EPS_TOGGLES = {
    {id = "WebhookEnabled", label = "Webhook Enabled", get = function() return WebhookEnabled end, set = function(v) WebhookEnabled = v end},
}

EPS_STEPS = {
    {id = "SaveWorld", label = "Save World", text = true, get = function() return SaveWorld end, set = function(v) SaveWorld = v end},
    {id = "GeigerWorld", label = "Geiger World", text = true, get = function() return (GeigerWorlds and GeigerWorlds[1]) or "" end, set = function(v) GeigerWorlds = { v } end},
    {id = "WebhookUrl", label = "Webhook URL", text = true, get = function() return WebhookUrl end, set = function(v) WebhookUrl = v end},
    {id = "SignalWait", label = "Signal Wait (ms)", step = 100, min = 100, get = function() return SignalWait end, set = function(v) SignalWait = v end},
    {id = "SettleWait", label = "Settle Wait (ms)", step = 100, min = 0, get = function() return SettleWait end, set = function(v) SettleWait = v end},
    {id = "MaxSteps", label = "Max Steps", step = 10, min = 1, get = function() return MaxSteps end, set = function(v) MaxSteps = v end},
    {id = "GreenRadius", label = "Green Radius", step = 1, min = 1, get = function() return GreenRadius end, set = function(v) GreenRadius = v end},
    {id = "TeleStepWait", label = "Tele Step Wait (ms)", step = 20, min = 20, get = function() return TeleStepWait end, set = function(v) TeleStepWait = v end},
    {id = "DropWait", label = "Drop Wait (ms)", step = 100, min = 0, get = function() return DropWait end, set = function(v) DropWait = v end},
    {id = "RetryWait", label = "Retry Wait (ms)", step = 500, min = 500, get = function() return RetryWait end, set = function(v) RetryWait = v end},
    {id = "RechargeWait", label = "Recharge Wait (s)", step = 5, min = 5, get = function() return RechargeWait end, set = function(v) RechargeWait = v end},
}

EPS_POS = {
    {id = "drop", label = "Drop Item", get = function() return tostring(DropX) .. ", " .. tostring(DropY) end},
    {id = "take", label = "Take Geiger", get = function() return tostring(TakeGeigerX) .. ", " .. tostring(TakeGeigerY) end},
    {id = "dead", label = "Dead Geiger Drop", get = function() return tostring(DeadDropX) .. ", " .. tostring(DeadDropY) end},
}

local function epsToggle(t)
    UI.Checkbox("cb_" .. t.id, {text = t.label, value = t.get() and true or false})
end

local function epsStep(st)
    if st.input or st.text then
        UI.Text("tx_" .. st.id, {text = st.label})
        UI.SameLine("sl1_" .. st.id, {})
        UI.Input("in_" .. st.id, {text = "", value = tostring(st.get()), width = 140})
        return
    end
    UI.Text("tx_" .. st.id, {text = EPS_StepText(st)})
    UI.SameLine("sl1_" .. st.id, {})
    UI.Button("dc_" .. st.id, {text = "-", width = 32})
    UI.SameLine("sl2_" .. st.id, {})
    UI.Button("ic_" .. st.id, {text = "+", width = 32})
end

local function epsPos(p)
    UI.Text("tx_pos_" .. p.id, {text = EPS_PosText(p)})
    UI.SameLine("slp_" .. p.id, {})
    UI.Button("pos_" .. p.id, {text = "Set Here"})
end

function EPS_BuildMenu()
    if not EPS_HAS_UI then return end
    UI.Window("eps_menu", {title = "EPSHAX GEIGER MENU", width = 420, height = 610})
    if UI.BeginTabBar("eps_tabs", {parent = "eps_menu"}) then
        if UI.BeginTabItem("eps_tab_main", {text = "Main"}) then
            for _, t in ipairs(EPS_TOGGLES) do epsToggle(t) end
            UI.Separator("eps_sep_main", {})
            epsStep(EPS_STEPS[1])
            epsStep(EPS_STEPS[2])
            epsStep(EPS_STEPS[3])
            UI.EndTabItem()
        end
        if UI.BeginTabItem("eps_tab_extra", {text = "Settings"}) then
            for i = 4, #EPS_STEPS do epsStep(EPS_STEPS[i]) end
            UI.Separator("eps_sep_pos", {})
            for _, p in ipairs(EPS_POS) do epsPos(p) end
            UI.EndTabItem()
        end
        UI.EndTabBar()
    end
    UI.Separator("eps_sep1", {parent = "eps_menu"})
    UI.Button("btn_start", {parent = "eps_menu", text = "START GEIGER", width = 150})
    UI.SameLine("sl_start", {parent = "eps_menu"})
    UI.Button("btn_stop", {parent = "eps_menu", text = "STOP", width = 90})
    UI.Text("eps_status", {parent = "eps_menu", text = "Status: Idle"})
    UI.Window("eps_bar", {title = "EPSHAX", width = 120, height = 64, visible = false})
    UI.Button("eps_open", {parent = "eps_bar", text = "MENU"})
end

function EPS_DoAction()
    local a = EPS_ACTION
    EPS_ACTION = nil
    if not a then return end
    local x, y = EPS_Here()
    if not x then return end
    if a == "drop" then
        DropX = x
        DropY = y
        EPS_Set("tx_pos_drop", {text = EPS_PosText(EPS_POS[1])})
    elseif a == "take" then
        TakeGeigerX = x
        TakeGeigerY = y
        EPS_Set("tx_pos_take", {text = EPS_PosText(EPS_POS[2])})
    elseif a == "dead" then
        DeadDropX = x
        DeadDropY = y
        EPS_Set("tx_pos_dead", {text = EPS_PosText(EPS_POS[3])})
    end
end

function EPS_Refresh()
    local text
    if EPS_RUNNING then
        local lootN = (Loot and #Loot) or 0
        text = "Running | World: " .. WorldName() .. " | Loot: " .. tostring(lootN)
    else
        text = "Status: Idle"
    end
    if text ~= EPS_LAST_STATUS then
        EPS_LAST_STATUS = text
        EPS_Set("eps_status", {text = text})
    end
end

function EPS_OnUI(id, event, value)
    if type(id) ~= "string" then return end
    if id == "eps_menu" and event == "close" then
        EPS_MENU_ON = false
        EPS_Set("eps_menu", {visible = false})
        EPS_Set("eps_bar", {visible = true})
    elseif id == "eps_open" then
        EPS_MENU_ON = true
        EPS_Set("eps_bar", {visible = false})
        EPS_Set("eps_menu", {visible = true})
    elseif id == "btn_start" then
        EPS_START = true
    elseif id == "btn_stop" then
        ScriptRunning = false
    elseif id:sub(1, 3) == "cb_" then
        local t = EPS_Find(EPS_TOGGLES, id:sub(4))
        if t then
            local b = value
            if type(b) ~= "boolean" then
                if type(UI) == "table" and type(UI.Get) == "function" then
                    local ok, snap = pcall(UI.Get, id)
                    if ok and type(snap) == "table" and snap.value ~= nil then b = snap.value and true or false end
                end
            end
            if b ~= nil then t.set(b and true or false) end
        end
    elseif id:sub(1, 3) == "dc_" or id:sub(1, 3) == "ic_" then
        local st = EPS_Find(EPS_STEPS, id:sub(4))
        if st then
            local cur = tonumber(st.get()) or 0
            local nv = cur + ((id:sub(1, 2) == "ic") and st.step or -st.step)
            if st.min and nv < st.min then nv = st.min end
            st.set(nv)
            EPS_Set("tx_" .. st.id, {text = EPS_StepText(st)})
        end
    elseif id:sub(1, 3) == "in_" then
        local st = EPS_Find(EPS_STEPS, id:sub(4))
        if st then
            local raw = value
            if type(raw) ~= "string" and type(raw) ~= "number" and type(UI) == "table" and type(UI.Get) == "function" then
                local ok, snap = pcall(UI.Get, id)
                if ok and type(snap) == "table" then raw = snap.value end
            end
            if st.text then
                local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if s ~= "" then st.set(s) end
            else
                local n = tonumber(raw)
                if n and n >= 0 then
                    n = math.floor(n)
                    if st.min and n < st.min then n = st.min end
                    st.set(n)
                end
            end
        end
    elseif id:sub(1, 4) == "pos_" then
        EPS_ACTION = id:sub(5)
    end
end

function EPS_MenuHook(id, event, value)
    local ok, err = pcall(EPS_OnUI, id, event, value)
    if not ok then Log("`4Menu error: " .. tostring(err)) end
end

EPS_BuildMenu()
EPS_AddMenuHook()
if type(Script) == "table" and type(Script.Every) == "function" then
    pcall(Script.Every, 1000, function() pcall(EPS_Refresh) end)
end
if not EPS_HAS_UI then Log("`9UI menu not available, starting GEIGER automatically.") end
while true do
    if not EPS_HAS_UI and not EPS_RAN then
        EPS_RAN = true
        EPS_START = true
    end
    if EPS_ACTION then
        local okA, errA = pcall(EPS_DoAction)
        if not okA then Log("`4Menu action error: " .. tostring(errA)) end
    end
    if EPS_START then
        EPS_START = false
        if EPS_RUNNING then
            Log("`9Script already running.")
        elseif not InWorld() then
            Log("`4Please Enter A World Before Running This Script!")
            EPS_Set("eps_status", {text = "Status: Enter a world first"})
            EPS_LAST_STATUS = ""
        else
            EPS_RUNNING = true
            ScriptRunning = true
            EPS_LAST_STATUS = ""
            pcall(EPS_Refresh)
            local okR, errR = pcall(Start)
            ScriptRunning = false
            EPS_RUNNING = false
            if not okR then Log("`4GEIGER error: " .. tostring(errR)) end
            pcall(AddHook, "OnUI", "epshaxgeigermenu", EPS_MenuHook)
            EPS_LAST_STATUS = ""
            pcall(EPS_Refresh)
            GeigerWebhook("GEIGER STOPPED", 15158332, {
                {name = "Account", value = SafeNick(), inline = true},
                {name = "World", value = WorldName(), inline = true},
            })
        end
    end
    Sleep(100)
end

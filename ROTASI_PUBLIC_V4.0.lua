Mode = "ROTASI"
StopAfterPTHT = false
RotasiFirst = "PNB"

BackgroundID = 12840
TakeMagFromBehind = true
VerticalPNB = false
MirrorPNB = false
pnbX = 0
pnbY = 0
TelX = 0
TelY = 0
AutoBuyWL = false
ConvertBGL = true
ConvertDLBGL = false
MaxGems = 400000
AutoBuff = true
AutoRemote = true
ConsumeArroz = true
ConsumeClover = false
ConsumeSongpyeon = false
AutoDonate = false
DonateX = 0
DonateY = 0
AutoBuyCheats = true
NoGemsDrop = true
SuckBgems = false
IgnoreOther = false

SeedID = 16879
PTHTBackgroundID = 3734
StartCount = 0
TotalPTHT = 3000
PlantY = 196
PointX = 0
PointY = 198
DelayLongPath = 150
MaxRadius = 10
DelayPlant = 125
DelayHarvest = 250
DelayUWS = 10500
DelayTake = 1000
DelayEntering = 8000
UseUWS = true
TakeUWS = true
UseVending = true
VendingX = 21
VendingY = 198
VendingBuyAmount = 250
VendingMaxAttempts = 15
UseMRAY = true
AutoRespawn = true
ConsumeLucky = false
MirrorPlant = false
Radio = true
AutoRemote = true
Lonely = false
AutoBuyCheatsPTHT = true
LoopBuyCheats = true
MissTree = 500
UseTreeReady = true

WebhookEnabled = true

if type(SetFPSLimit) == "function" then pcall(SetFPSLimit, 30) end
WebhookUrl = ""
DelayWebhook = 5
WebhookFooter = "Creative Growtopia"

if type(Mode) ~= "string" then Mode = "ROTASI" end
Mode = Mode:upper()
if SeedID == 0 then SeedID = nil end
if type(UseVending) ~= "boolean" then UseVending = false end
if type(TakeUWS) ~= "boolean" then TakeUWS = false end
if type(UseUWS) ~= "boolean" then UseUWS = true end
if (tonumber(TotalPTHT) or 0) <= 0 then TotalPTHT = 3000 end
if not pnbX or pnbX == 0 or not pnbY or pnbY == 0 then
    local ok, me = pcall(GetLocal)
    if ok and me and me.pos then
        pnbX = math.floor(me.pos.x / 32)
        pnbY = math.floor(me.pos.y / 32)
    end
end
if not TelX or TelX == 0 or not TelY or TelY == 0 then
    local ok, me = pcall(GetLocal)
    if ok and me and me.pos then
        TelX = math.floor(me.pos.x / 32)
        TelY = math.floor(me.pos.y / 32)
    end
end
if not DonateX or DonateX == 0 or not DonateY or DonateY == 0 then
    local ok, me = pcall(GetLocal)
    if ok and me and me.pos then
        DonateX = math.floor(me.pos.x / 32)
        DonateY = math.floor(me.pos.y / 32)
    end
end

function Log(x)
    pcall(LogToConsole, "`9[EPSHAX]`1 " .. tostring(x))
end

local lastLogKeys = {}
function LogOnce(channel, msg)
    if lastLogKeys[channel] ~= msg then
        lastLogKeys[channel] = msg
        Log(msg)
    end
end

function ResetLogOnce(channel)
    lastLogKeys[channel] = nil
end

local lastLogTimes = {}
function LogEvery(channel, seconds, msg)
    local now = 0
    if type(os) == "table" and type(os.time) == "function" then
        local ok, t = pcall(os.time)
        if ok then now = tonumber(t) or 0 end
    end
    if now == 0 then
        if lastLogKeys[channel] ~= msg then
            lastLogKeys[channel] = msg
            Log(msg)
        end
        return
    end
    if now - (lastLogTimes[channel] or -999999) >= seconds then
        lastLogTimes[channel] = now
        Log(msg)
    end
end

function SafeTime()
    if type(os) ~= "table" or type(os.time) ~= "function" then return 0 end
    local ok, t = pcall(os.time)
    return (ok and tonumber(t)) or 0
end

function TextOverlay(text)
    pcall(SendVariantList, {[0] = "OnTextOverlay", [1] = tostring(text)})
end

local function SafeItemId(name)
    if type(GetItemInfo) ~= "function" then return nil end
    local ok, info = pcall(GetItemInfo, name)
    if ok and info and info.id then return info.id end
    return nil
end

local itemNameCache = {}
function GetItemNameById(id)
    id = tonumber(id)
    if not id or id <= 0 then return "N/A" end
    if itemNameCache[id] then return itemNameCache[id] end
    local ok, info = pcall(GetItemInfo, id)
    if ok and info and info.name and tostring(info.name) ~= "" then
        itemNameCache[id] = tostring(info.name)
        return itemNameCache[id]
    end
    return "N/A"
end

function InWorld()
    local ok, tile = pcall(GetTile, 0, 0)
    local okw, w = pcall(GetWorld)
    return okw and w ~= nil
end

function Online()
    if not InWorld() then return false end
    local ok, me = pcall(GetLocal)
    return ok and me ~= nil
end

function SafeTile(x, y)
    if not InWorld() then return nil end
    local ok, t = pcall(GetTile, x, y)
    if ok then return t end
    return nil
end

function TileExists(x, y)
    if not MAX_X or not MAX_Y then return false end
    if x < 0 or x > MAX_X or y < 0 or y > MAX_Y then return false end
    local ok, tile = pcall(GetTile, x, y)
    return ok and tile ~= nil
end

function MyTile()
    local ok, me = pcall(GetLocal)
    if not ok or not me or not me.pos then return nil, nil end
    return math.floor(me.pos.x / 32), math.floor(me.pos.y / 32)
end

function SafeNick()
    local ok, l = pcall(GetLocal)
    if not ok or not l or not l.name then return "Unknown" end
    return tostring(l.name):gsub("`%S", ""):match("%S+") or "Unknown"
end

function RefreshWorldSize()
    local ok, w = pcall(GetWorld)
    local wx = ok and w and tonumber(w.width) or 199
    local wy = ok and w and tonumber(w.height) or 199
    if wx <= 1 then wx = 199 end
    if wy <= 1 then wy = 199 end
    WORLD_W, WORLD_H = wx, wy
    MAX_X, MAX_Y = wx - 1, wy - 1
    return wx, wy
end

function GetGems()
    local ok, g = pcall(function()
        local fn = GetPlayerInfo or GetPlayerItems
        local p = fn and fn()
        return p and p.gems or 0
    end)
    return ok and tonumber(g) or 0
end

function inv(id)
    local ok, list = pcall(GetInventory)
    if not ok or type(list) ~= "table" then return 0 end
    for _, item in pairs(list) do
        if item.id == id then return item.amount end
    end
    return 0
end

function ObjectsList()
    if type(Client) == "table" and type(Client.GetObjects) == "function" then
        local ok, list = pcall(Client.GetObjects)
        if ok and type(list) == "table" then
            local out = {}
            for _, o in pairs(list) do
                local ox, oy
                if o.pos then ox, oy = o.pos.x, o.pos.y
                else ox, oy = o.x, o.y end
                out[#out + 1] = {
                    id = o.id or o.itemID or o.item_id,
                    amount = o.amount or o.count or o.quantity or 1,
                    oid = o.oid,
                    pos = (ox and oy) and { x = ox, y = oy } or nil,
                }
            end
            return out
        end
    end
    if type(GetObjectList) == "function" then
        local ok, list = pcall(GetObjectList)
        if ok and type(list) == "table" then return list end
    end
    return {}
end

function obj(id)
    if not id or id == 0 then return 0 end
    local total = 0
    for _, o in pairs(ObjectsList()) do
        if o.id == id then
            total = total + (tonumber(o.amount) or 1)
        end
    end
    return total
end

PGemsID = SafeItemId("Pink Gemstone")
BGemsID = SafeItemId("Infinity Gems")

function SafeRaw(pkt)
    if not Online() then return false end
    return pcall(SendPacketRaw, false, pkt)
end

function SafeSend(t, str)
    if not InWorld() then return false end
    return pcall(SendPacket, t, str)
end

function JoinWorld(name)
    name = tostring(name or WorldName or "")
    if name == "" or name == "Unknown" then return false end
    return pcall(SendPacket, 3, "action|join_request\nname|" .. name .. "\n|\ninvitedWorld|0")
end

function InNamedWorld(name)
    if not InWorld() then return false end
    local ok, w = pcall(GetWorld)
    if not ok or not w then return false end
    local cur = tostring(w.name or ""):upper()
    return cur ~= "" and cur == tostring(name or WorldName or ""):upper()
end

function JoinMainWorld(maxAttempts, needName)
    maxAttempts = maxAttempts or 10
    local function arrived()
        if needName then return InNamedWorld(WorldName) end
        return InWorld()
    end
    local attempts = 0
    while ScriptRunning and not arrived() and attempts < maxAttempts do
        attempts = attempts + 1
        Log(("Back To `0%s (attempt #%d)"):format(tostring(WorldName), attempts))
        JoinWorld(WorldName)
        local left = 15000
        while left > 0 and ScriptRunning and not arrived() do
            local step = left > 500 and 500 or left
            Sleep(step)
            left = left - step
        end
    end
    return arrived()
end

function SafeChange(name, value)
    if type(ChangeValue) ~= "function" then return end
    pcall(ChangeValue, name, value)
end

function Wrench(x, y)
    SafeRaw({
        type = 3, state = 32, value = 32,
        px = x, py = y, x = x * 32, y = y * 32
    })
end

function wrenchMe()
    local ok, me = pcall(GetLocal)
    if not ok or not me then return end
    pcall(SendPacket, 2, "action|wrench\n|netid|" .. tostring(me.netid))
end

function SetPos(x, y)
    local ok, me = pcall(GetLocal)
    if ok and me then
        pcall(SendVariantList, {
            [0] = "OnSetPos",
            [1] = { x = x * 32, y = y * 32 }
        }, me.netid)
    end
end

function FindTPVertical(x, y)
    SafeRaw({ state = 32, x = x * 32 - 1, y = y * 32 - 1, px = -1, py = -1 })
end

function FindTPLeft(x, y)
    SafeRaw({ state = 48, x = x * 32, y = y * 32, px = x, py = y })
end

function FindTPRight(x, y)
    SafeRaw({ state = 16, x = x * 32, y = y * 32, px = x, py = y })
end

function GoPath(t, s, v, x, y)
    if not InWorld() then return end
    SafeRaw({ type = t, state = s, value = v, px = x, py = y, x = x * 32, y = y * 32 })
    if t == nil then
        SetPos(x, y)
    end
end

function gOgOPath(x, y)
    GoPath(nil, nil, nil, x, y)
    GoPath(3, 1, 0, x, y)
end

function GetPath(x, y)
    GoPath(nil, nil, nil, x, y)
end

function FindTP(x, y)
    if not InWorld() then return end
    local lx, ly = MyTile()
    if not lx then return end
    while ly ~= y do
        if not InWorld() or not ScriptRunning then return end
        ly = ly + (y > ly and 1 or -1)
        gOgOPath(lx, ly)
        Sleep(100)
    end
    while lx ~= x do
        if not InWorld() or not ScriptRunning then return end
        lx = lx + (x > lx and 1 or -1)
        gOgOPath(lx, ly)
        Sleep(100)
    end
end

function TelePath(tx, ty)
    if not InWorld() then return end
    local okL, player = pcall(GetLocal)
    if not okL or not player or not player.pos then return end
    local px = math.floor(player.pos.x / 32)
    local py = math.floor(player.pos.y / 32)
    local distance = math.abs(px - tx) + math.abs(py - ty)
    if distance <= 10 then ShortDelay = true
    else ShortDelay = false end
    if ShortDelay then return GetPath(tx, ty) end
    local cx = player.pos.x // 32
    local cy = player.pos.y // 32
    if cx == tx and cy == ty then return end
    local function sign(n) return (n > 0 and 1) or (n < 0 and -1) or 0 end
    local stepSize = 2
    local tryPer = 5
    local maxSteps = (TELEPATH_MAX_STEPS and TELEPATH_MAX_STEPS > 0) and TELEPATH_MAX_STEPS or 500
    local steps = 0
    while (cx ~= tx or cy ~= ty) and InWorld() and ScriptRunning and steps < maxSteps do
        steps = steps + 1
        local dx, dy = tx - cx, ty - cy
        local nx, ny = cx, cy
        if math.abs(dx) >= math.abs(dy) then
            nx = cx + sign(dx) * math.min(stepSize, math.abs(dx))
        else
            ny = cy + sign(dy) * math.min(stepSize, math.abs(dy))
        end
        gOgOPath(nx, ny)
        local arrived = false
        for i = 1, tryPer do
            Sleep(ShortDelay and 0 or DelayLongPath)
            if not InWorld() then return end
            local p2 = GetLocal()
            if p2 and p2.pos and (p2.pos.x // 32) == nx and (p2.pos.y // 32) == ny then
                arrived = true
                break
            end
        end
        if arrived then cx, cy = nx, ny
        else
            local pcur = GetLocal()
            if pcur and pcur.pos then
                cx = pcur.pos.x // 32
                cy = pcur.pos.y // 32
            end
        end
    end
end

function SleepStop(ms)
    local left = ms
    while left > 0 and ScriptRunning do
        local step = left > 250 and 250 or left
        Sleep(step)
        left = left - step
    end
end

function esc(s)
    s = tostring(s or "")
    s = s:gsub("\\", "\\\\")
    s = s:gsub('"', '\\"')
    s = s:gsub("\n", "\\n")
    s = s:gsub("\r", "")
    s = s:gsub("\t", "\\t")
    return s
end

WebhookAPIVersion = WebhookAPIVersion

local function WebhookPostLegacy(url, data, timeout_ms)
    local ok, err = pcall(MakeRequest, url, "POST",
        {["Content-Type"] = "application/json"}, data)
    if ok then return true end
    local ok2, err2 = pcall(MakeRequest, url, "POST",
        {["Content-Type"] = "application/json"}, data, timeout_ms)
    if ok2 then return true end
    return false, err or err2
end

local function WebhookPostNew(url, data, timeout_ms)
    local timeout_sec = math.max(1, math.ceil((tonumber(timeout_ms) or 8000) / 1000))
    local ok, err = pcall(MakeRequest, url,
        {["Content-Type"] = "application/json"}, data,
        {method = "POST", timeout = timeout_sec, follow = true})
    if not ok then return false, err end
    return true
end

local function WebhookDeliver(data)
    if type(MakeRequest) == "function" then
        local order = (WebhookAPIVersion == "new") and {"new", "legacy"} or {"legacy", "new"}
        local last_err = nil
        for _, ver in ipairs(order) do
            local fn = (ver == "new") and WebhookPostNew or WebhookPostLegacy
            local ok, err = fn(WebhookUrl, data, 8000)
            if ok then
                if WebhookAPIVersion ~= ver then
                    WebhookAPIVersion = ver
                    Log("Webhook API detected: " .. ver)
                end
                Log("Webhook sent.")
                return true
            end
            last_err = err
        end
        Log("`4Webhook MakeRequest failed: " .. tostring(last_err))
    end
    if type(Http) == "table" and type(Http.Post) == "function" then
        local ok = pcall(Http.Post, WebhookUrl, data,
            {["Content-Type"] = "application/json"})
        if ok then Log("Webhook sent (Http.Post).") return true end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok = pcall(syn.request, {
            Url = WebhookUrl, Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = data
        })
        if ok then Log("Webhook sent (syn.request).") return true end
    end
    Log("`4Webhook failed: no HTTP function available.")
    return false
end

local webhookQueue = {}

local function ProcessWebhookQueue()
    while #webhookQueue > 0 do
        local data = table.remove(webhookQueue, 1)
        local ok, err = pcall(WebhookDeliver, data)
        if not ok then Log("`4Webhook error: " .. tostring(err)) end
    end
end

function SendWebhook(data)
    if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" or not data then return false end
    table.insert(webhookQueue, data)

    local ok, err = pcall(ProcessWebhookQueue)
    if not ok then Log("`4Webhook error: " .. tostring(err)) end
    return true
end

function FNum(num)
    num = tonumber(num) or 0
    if num >= 1.0E9 then
        return string.format("%.2fB", num / 1.0E9)
    elseif num >= 1000000.0 then
        return string.format("%.1fM", num / 1000000.0)
    elseif num >= 1000.0 then
        return string.format("%.0fK", num / 1000.0)
    else
        return tostring(num)
    end
end

function FDot(num)
    local s = tostring(math.floor(tonumber(num) or 0))
    local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
    return (out:gsub("^%.", ""))
end

function FTime(sec)
    sec = math.max(0, tonumber(sec) or 0)
    local days = math.floor(sec / 86400)
    local hours = math.floor(sec % 86400 / 3600)
    local minutes = math.floor(sec % 3600 / 60)
    local seconds = math.floor(sec % 60)
    if days > 0 then
        return string.format("%sd %sh %sm %ss", days, hours, minutes, seconds)
    elseif hours > 0 then
        return string.format("%sh %sm %ss", hours, minutes, seconds)
    elseif minutes > 0 then
        return string.format("%sm %ss", minutes, seconds)
    else
        return string.format("%ss", seconds)
    end
end

local function WebhookFooterText()
    local clock = os and os.date and os.date("%H:%M") or "--:--"
    return (WebhookFooter or "Creative Growtopia") .. " (Today At " .. clock .. ")"
end

local function BuildEmbed(title, color, fields, footerText)
    local parts = {}
    for _, f in ipairs(fields) do
        parts[#parts + 1] = string.format(
            '{"name":"%s","value":"%s","inline":%s}',
            esc(f.name), esc(f.value), f.inline and "true" or "false"
        )
    end
    return '{"embeds":[{'
        .. '"title":"' .. esc(title) .. '",'
        .. '"color":' .. tostring(tonumber(color) or 3066993) .. ','
        .. '"fields":[' .. table.concat(parts, ",") .. '],'
        .. '"footer":{"text":"' .. esc(footerText or WebhookFooterText()) .. '"}' 
        .. ',"thumbnail":{"url":"https://raw.githubusercontent.com/RhnEpshuggerson/epshax-script/main/tenor.png"}'
        .. '}]}'
end

function SendNotifyWebhook(title, text, color)
    pcall(function()
        if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" then return end
        local payload = BuildEmbed(title, color, {
            {name = "<:player:1583294675995988128> Account", value = Nick or "?", inline = false},
            {name = "<:signal:1583294612527906978> World", value = WorldName or "?", inline = false},
            {name = "Status", value = text, inline = false},
        }, WebhookFooterText())
        SendWebhook(payload)
    end)
end

PNB_MagTotal = PNB_MagTotal or 0
PTHT_MagTotal = PTHT_MagTotal or 0

function SendStatusWebhook(phase)
    local ok, err = pcall(function()
        if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" then return end
        local uptime = math.max(0, SafeTime() - (StartTime or 0))
        local gems = GetGems() or 0
        local days = math.floor(uptime / 86400)
        local hours = math.floor(uptime % 86400 / 3600)
        local minutes = math.floor(uptime % 3600 / 60)
        local seconds = math.floor(uptime % 60)
        local uptimeText = string.format("%dd %dh %dm %ds", days, hours, minutes, seconds)
        local pnbTotal = PNB_MagTotal
        if (not pnbTotal or pnbTotal == 0) and phase == "PNB" and Mag then pnbTotal = #Mag end
        local pnbNow = (phase == "PNB") and (Now or 0) or 0
        local fields = {
            {name = "<:player:1583294675995988128> Account", value = Nick or "?", inline = false},
            {name = "<:signal:1583294612527906978> World", value = WorldName or "?", inline = false},
            {name = "Phase", value = tostring(phase or Mode or "?"), inline = false},
            {name = "<:magplant:1583295462692360363> MAGPLANT PNB", value = tostring(pnbNow) .. "/" .. tostring(pnbTotal or 0), inline = false},
            {name = "<:magplant:1583295462692360363> MAGPLANT PTHT", value = tostring(PTHT_MagTotal or 0), inline = false},
            {name = "PTHT", value = tostring(PTHT or 0) .. "/" .. tostring(TotalPTHT or 0), inline = false},
            {name = "CONSUMABLE", value = string.format("<:arroz:1550006242989056010> %d\n<:songpyeon:1550006270856138832> %d\n<:eggbenedict:1550006197757677599> %d", inv(4604), inv(1056), inv(1474)), inline = false},
            {name = "GEMS SECTION", value = "<:GemSprites:1550006138559275038> " .. FDot(gems), inline = false},
            {name = "Total LOCK", value = string.format("<:bgl:1550131186024849539> %d  <:dl:1550130284291428402> %d", inv(7188), inv(1796)), inline = false},
            {name = "<:clockss:1583295363975225344> UPTIME", value = uptimeText, inline = false},
        }
        SendWebhook(BuildEmbed("ROTASI STATUS", 3066993, fields, WebhookFooterText()))
        Log("Sending status webhook...")
    end)
    if not ok then Log("`4SendStatusWebhook error: " .. tostring(err)) end
end

local lastWebhookTime = 0
function CheckWebhookTime(phase)
    if not WebhookEnabled then return end
    local now = SafeTime()
    if now == 0 then return end
    local delay = (tonumber(DelayWebhook) or 5) * 60
    if now - lastWebhookTime >= delay then
        lastWebhookTime = now
        SendStatusWebhook(phase)
    end
end

local function Safe(name, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then Log("`4" .. tostring(name) .. " error: " .. tostring(err)) end
    return ok
end

function GetMagRange(a, b, bg)
    local tiles = {}
    local ex = math.min(a, MAX_X)
    local ey = math.min(b, MAX_Y)
    if TakeMagFromBehind then
        for y = ey, 0, -1 do
            for x = ex, 0, -1 do
                if TileExists(x, y) then
                    local t = GetTile(x, y)
                    if t and t.fg == 5638 and t.bg == bg then
                        table.insert(tiles, { x = x, y = y })
                    end
                end
            end
        end
    else
        for y = 0, ey do
            for x = 0, ex do
                if TileExists(x, y) then
                    local t = GetTile(x, y)
                    if t and t.fg == 5638 and t.bg == bg then
                        table.insert(tiles, { x = x, y = y })
                    end
                end
            end
        end
    end
    return tiles
end

function ScanMag(bg)
    Mag = {}
    if not InWorld() then return Mag end
    RefreshWorldSize()
    if TileExists(209, 0) then Mag = GetMagRange(209, 209, bg)
    elseif TileExists(199, 0) then Mag = GetMagRange(199, 199, bg)
    elseif TileExists(149, 0) then Mag = GetMagRange(149, 149, bg)
    elseif TileExists(99, 0) then Mag = GetMagRange(99, 59, bg)
    elseif TileExists(29, 0) then Mag = GetMagRange(29, 29, bg)
    else Mag = GetMagRange(MAX_X, MAX_Y, bg) end
    Log("Found " .. #Mag .. " magplants (bg=" .. tostring(bg) .. ")")
    return Mag
end

function AutoConvert()
    Sleep(500)
    MaxGems = MaxGems or 400000
    local Gems = GetGems()

    if SuckBgems then
        if not BGemsID then BGemsID = SafeItemId("Infinity Gems") end
        if BGemsID then
            local okB, countB = pcall(obj, BGemsID)
            if okB and countB >= 1000 then
                LogEvery("suck", 30, "Sucking Black Gems (" .. tostring(countB) .. " on the floor)...")
                SafeSend(2, [[
action|dialog_return
dialog_name|popup
buttonClicked|bgem_suckall
]])
                Sleep(1000)
            end
        else
            LogEvery("bgemsid", 60, "`4BGems item not found, Suck BGems skipped.")
        end
    end

    if AutoDonate then
        if inv(7188) > 2 then
            LogEvery("donate", 30, "Donating 2 BGL at X: " .. tostring(DonateX) .. ", Y: " .. tostring(DonateY))
            Wrench(DonateX, DonateY)
            Sleep(400)
            SafeSend(2, "action|dialog_return\ndialog_name|donate_item\nx|" .. DonateX .. "|\ny|" .. DonateY .. "|\nitem|7188|\ndoncount|2\n")
            Sleep(1000)
        end
    end

    if AutoBuyWL then
        if inv(242) < 100 and inv(1796) < 100 and inv(7188) < 100 and Gems >= MaxGems then
            LogEvery("convert", 30, "Gems reached the limit, buying World Lock pack...")
            SafeSend(2, "action|buy\nitem|buy_worldlockpack")
            Sleep(1000)
        elseif inv(242) >= 100 and inv(1796) < 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Converting 100 World Lock into Diamond Lock...")
            SafeRaw({type = 10, value = 242})
            Sleep(1000)
        elseif inv(1796) >= 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Converting 100 Diamond Lock into BGL at the telephone...")
            SafeSend(2, [[
action|dialog_return
dialog_name|telephone
num|53785|
x|]] .. TelX .. [[
|
y|]] .. TelY .. [[
|
buttonClicked|bglconvert]])
            Sleep(1000)
        elseif inv(7188) >= 100 then
            LogEvery("convert", 30, "Combining 100 BGL (make_bgl)...")
            SafeSend(2, [[
action|dialog_return
dialog_name|info_box
buttonClicked|make_bgl]])
            Sleep(1000)
        end
    end

    if ConvertDLBGL then
        if Gems >= MaxGems and inv(1796) < 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Gems reached the limit, converting gems to Diamond Lock at the telephone...")
            SafeSend(2, [[
action|dialog_return
dialog_name|telephone
num|53785|
x|]] .. TelX .. [[
|
y|]] .. TelY .. [[
|
buttonClicked|dlconvert]])
            Sleep(1000)
        elseif inv(1796) >= 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Converting 100 Diamond Lock into BGL at the telephone...")
            SafeSend(2, [[
action|dialog_return
dialog_name|telephone
num|53785|
x|]] .. TelX .. [[
|
y|]] .. TelY .. [[
|
buttonClicked|bglconvert]])
            Sleep(1000)
        elseif inv(7188) >= 100 then
            LogEvery("convert", 30, "Combining 100 BGL (make_bgl)...")
            SafeSend(2, [[
action|dialog_return
dialog_name|info_box
buttonClicked|make_bgl]])
            Sleep(1000)
        end
    end

    if ConvertBGL then
        if Gems > MaxGems and inv(7188) < 100 then
            LogEvery("convert", 30, "Gems reached the limit, converting gems to BGL at the telephone...")
            SafeSend(2, "action|dialog_return\ndialog_name|telephone\nnum|53785|\nx|" .. TelX .. "|\ny|" .. TelY .. "|\nbuttonClicked|bglconvert2")
            Sleep(1000)
        elseif inv(7188) >= 100 then
            LogEvery("convert", 30, "Combining 100 BGL (make_bgl)...")
            SafeSend(2, [[
action|dialog_return
dialog_name|info_box
buttonClicked|make_bgl]])
            Sleep(1000)
        end
    end
end

function CheatTurnOff()
    SafeSend(2, [[
action|dialog_return
dialog_name|cheats
check_autofarm|0
check_bfg|0
check_gems|1

check_lonely|]] .. CheckIgnore .. [[

check_ignoreo|]] .. CheckIgnore .. [[

check_ignoref|]] .. CheckIgnore)
end

function CheatTurnOn()
    SafeSend(2, [[
action|dialog_return
dialog_name|cheats
check_autofarm|1
check_bfg|1

check_autobuff|]] .. CheckBuff .. [[

check_autoremote|]] .. CheckRemote .. [[

check_gems|]] .. CheckGems .. [[

check_lonely|]] .. CheckIgnore .. [[

check_ignoreo|]] .. CheckIgnore .. [[

check_ignoref|]] .. CheckIgnore)
end

function AutoConsume(id)
    SafeRaw({
        type = 3, value = id, px = pnbX, py = pnbY, x = pnbX * 32, y = pnbY * 32
    })
    Sleep(500)
end

function EnableGhost()
    if Ghost then
        Ghost = false
        Log("Toggling ghost mode (/ghost)")
        Sleep(500)
        SafeSend(2, "action|input\n|text|/ghost")
        if IgnoreOther then
            Log("Re-entering the world to apply Ignore Other...")
            JoinWorld(WorldName)
            Sleep(2000)
        end
    end
end

PNB_EmptySeconds = 30

function PNB_AllChecked()
    if not Mag or #Mag == 0 then return false end
    if not PNB_Checked then return false end
    for i = 1, #Mag do
        if not PNB_Checked[i] then return false end
    end
    return true
end

function PNB_ShouldSwitch()
    if PNB_Done then return false end
    if not Mag or #Mag == 0 then return true end
    if not PNB_EmptySince then return false end
    if not PNB_AllChecked() then
        PNB_AllEmptyAt = nil
        return false
    end
    local now = SafeTime()
    if not PNB_AllEmptyAt then PNB_AllEmptyAt = now end
    return (now - PNB_AllEmptyAt) >= (PNB_EmptySeconds or 30)
end

function PNB_AdvanceMag()
    if not Mag or #Mag == 0 then PNB_Done = true return end
    if not PNB_EmptySince then PNB_EmptySince = SafeTime() end
    if not PNB_Checked then PNB_Checked = {} end
    if Now then PNB_Checked[Now] = true end
    PNB_AllEmptyAt = nil
    Now = (Now >= #Mag) and 1 or (Now + 1)
    CheatStopped = true
    PNB_NextWrench = 0
    PNB_WaitTicks = 0
    ResetLogOnce("takeremote")
    Log(("Moving to Magplant #%d/%d."):format(Now, #Mag))
end

function PNB_WrenchCurrent()
    local m = Mag and Mag[Now]
    if not m or not m.x or not m.y then return false end
    LogOnce("takeremote", ("Taking remote from Magplant #%d/%d at X: %d, Y: %d"):format(Now, #Mag, m.x, m.y))
    FindTP(m.x, m.y - 1)
    Wrench(m.x, m.y)
    CheatStopped = false
    PNB_WaitTicks = 0
    PNB_NextWrench = SafeTime() + 4
    Sleep(500)
    return true
end

function AutoPNB()
    if not Mag or #Mag == 0 then return false end
    if not Now or Now < 1 then Now = 1 end
    if Now > #Mag then Now = 1 end
    if Ghost then return EnableGhost() end
    if not PNB_Done and PNB_EmptySince then
        if PNB_AllChecked() then
            if PNB_ShouldSwitch() then
                PNB_Done = true
                Log("All " .. #Mag .. " magplants are empty for " .. tostring(PNB_EmptySeconds or 30) .. " seconds. Switching to PTHT.")
                TextOverlay("`9[EPSHAX] `1All Magplant Empty, Switching To PTHT...")
                return true
            else
                LogEvery("pnbcheck", 5, ("All %d magplants are empty. Waiting for switch timer."):format(#Mag))
                Sleep(500)
                return true
            end
        else
            local checked = 0
            for i = 1, #Mag do
                if PNB_Checked and PNB_Checked[i] then checked = checked + 1 end
            end
            LogEvery("pnbcheck", 5, ("Checking magplants: %d/%d empty."):format(checked, #Mag))
        end
    end

    if BlockSB and InWorld() then
        BlockSB = false
        Sleep(500)
        Log("Disabling radio (/radio)")
        SafeSend(2, "action|input\n|text|/radio")
    end

    if not InWorld() then
        Log("`4Disconnected! Reconnecting...")
        Sleep(2300)
        if not JoinMainWorld(10) then return false end
        Log("`2Successfully Join World")
        wrenchMe()
        Sleep(1400)
        if Ghost then EnableGhost() end
        MagW = false
        GetRemote = false
    end

    local okw, gw = pcall(GetWorld)
    if not okw or gw == nil then
        Sleep(500)
        return false
    end
    if gw.name ~= WorldName then
        Log("`4Invalid World. Going back to " .. tostring(WorldName))
        Sleep(2300)
        if not JoinMainWorld(10, true) then return false end
        wrenchMe()
        Sleep(1400)
        if Ghost then EnableGhost() end
        MagW = false
        GetRemote = false
        return true
    end

    if arroz and ConsumeArroz and GetRemote and not AutoBuff then
        LogEvery("eat", 30, "Arroz buff expired, eating Arroz...")
        FindTP(pnbX, pnbY); Sleep(2000); AutoConsume(4604); return true
    elseif clover and ConsumeSongpyeon and GetRemote and not AutoBuff then
        LogEvery("eat", 30, "Lucky buff expired, eating Songpyeon...")
        FindTP(pnbX, pnbY); Sleep(2000); AutoConsume(1056); return true
    elseif clover and ConsumeClover and GetRemote and not AutoBuff then
        LogEvery("eat", 30, "Lucky buff expired, eating Clover...")
        FindTP(pnbX, pnbY); Sleep(2000); AutoConsume(528); return true
    elseif cheat and AutoBuyCheats then
        LogEvery("buycheat", 30, "Cheat expired, buying cheats...")
        SafeSend(2, [[
action|dialog_return
dialog_name|buycheat
dialog_name|cheats
buttonClicked|1
]])
        Sleep(5000)
        MagW = false
        GetRemote = false
        CheatOff = true
        Sleep(2000)
        return true
    end

    if CheatOff and not GetRemote then
        Sleep(500)
        CheatOff = false
        CheatTurnOff()
        Log(("Stop PnB! Last Magplant On #%d"):format(Now))
        CheatStopped = true
        Taking = true
    end

    if GetRemote then
        if pnbX and pnbY then
            if not Taking then
                local lx, ly = MyTile()
                if lx then
                    if lx ~= pnbX or ly ~= pnbY then
                        LogEvery("walk", 10, "Moving to PnB position X: " .. math.floor(pnbX) .. ", Y: " .. math.floor(pnbY))
                        CheatTurnOff(); Sleep(650); wrenchMe()
                        FindTP(pnbX, pnbY)
                        PendingCheatOn = true
                        CheatOn = false
                    else
                        if PendingCheatOn then
                            local lx2, ly2 = MyTile()
                            if lx2 and lx2 == pnbX and ly2 == pnbY then
                                PendingCheatOn = false
                                CheatOn = true
                                Log("Arrived at PnB: enabling CheatOn.")
                                if VerticalPNB then
                                    Log("Vertical PNB: teleporting to vertical spot")
                                    FindTPVertical(pnbX, pnbY); Sleep(190); FindTPVertical(pnbX, pnbY)
                                elseif MirrorPNB then
                                    Log("Mirror PNB: teleporting to the left spot")
                                    FindTPLeft(pnbX, pnbY); Sleep(190); FindTPLeft(pnbX, pnbY)
                                else
                                    FindTPRight(pnbX, pnbY); Sleep(190); FindTPRight(pnbX, pnbY)
                                end
                                Sleep(2000)
                            else return end
                        end
                        if CheatOn then
                            CheatOn = false
                            CheatTurnOn()
                            Log(string.format("Start PnB! On Position X : `2%d, `1Y : `2%d", pnbX, pnbY))
                        end
                        AutoConvert()
                    end
                end
            end
            return true
        end
    else
        if PNB_Done then return true end
        local m = Mag[Now]
        if m and m.x and m.y then
            local tnow = SafeTime()
            PNB_WaitTicks = (PNB_WaitTicks or 0) + 1
            local retry = CheatStopped
            if not retry then
                if tnow > 0 then
                    retry = tnow >= (PNB_NextWrench or 0)
                else
                    retry = PNB_WaitTicks >= 8
                end
            end
            if retry then
                Sleep(500)
                PNB_WrenchCurrent()
                return true
            else
                LogEvery("pnbwait", 5, ("Waiting for dialog from Magplant #%d/%d..."):format(Now, #Mag))
                Sleep(500)
            end
        else
            Log("AutoPNB: Current mag missing, advancing to next.")
            PNB_AdvanceMag()
            Taking = true
            return true
        end
    end
    return false
end

function onvariantPNB(var)
    local ev = var[0]
    local v1 = var[1]
    local v2 = var[2]

    if ev == "OnSDBroadcast" then
        Log("Super Broadcast detected, toggling /radio")
        SafeSend(2, "action|input\n|text|/radio")
    elseif type(v1) == "string" and v1:find("backpack slots.") then
        if v1:find("Ghost in the shell") then Ghost = false else Ghost = true end
        if v1:find("Breaking Gems") then arroz = false else arroz = true end
        if v1:find("Lucky!") then clover = false else clover = true end
        if v1:find("Cheater") then cheat = false else cheat = true end
        LogEvery("status", 20, ("Buff status: Ghost=%s, Arroz=%s, Lucky=%s, Cheater=%s"):format(
            Ghost and "OFF" or "ON", arroz and "OFF" or "ON", clover and "OFF" or "ON", cheat and "OFF" or "ON"))
        return false
    elseif ev == "OnConsoleMessage" then
        if type(v1) == "string" and v1:find("Radio enabled,") then BlockSB = true end
        if type(v1) == "string" and v1:find("World Locked") then
            if v1:find(tostring(WorldName)) then
                Log("World locked message received for this world.")
                MagW = false; GetRemote = false
            else
                Log("World locked message received for another world, going back to " .. tostring(WorldName))
                MagW = false; GetRemote = false; Ghost = true
                JoinWorld(WorldName)
            end
        end
        if type(v1) == "string" and v1:find("Your luck has worn off.") then
            Log("Lucky buff worn off.")
            clover = true
        end
        if type(v1) == "string" and v1:find("Your stomach's rumbling.") then
            Log("Arroz buff worn off.")
            arroz = true
        end
        if type(v1) == "string" and v1:find("boringness.") then
            Log("Cheat expired (boringness).")
            cheat = true
        end
        if type(v1) == "string" and v1:find("You're luckier than before!") then
            Log("Lucky buff active.")
            clover = false
        end
        if type(v1) == "string" and v1:find("chance of a gem") then
            Log("Arroz buff active.")
            arroz = false
        end
        if type(v1) == "string" and v1:find("cheater!") then
            Log("Cheat active.")
            cheat = false
        end
    end

    if not MagW then if not Ghost then MagW = true end end

    if ev == "OnTalkBubble" then
        if type(v2) == "string" and v2:find("You received a MAGPLANT 5000 Remote") then
            Log(("Remote received from Magplant #%d"):format(Now or 0))
            ResetLogOnce("takeremote")
            GetRemote = true; PendingCheatOn = true; Taking = false
            PNB_MissCount = 0
        elseif type(v2) == "string" and v2:find("The MAGPLANT 5000 is empty") and GetRemote and not PNB_Done then
            Log(("Magplant #%d is empty, moving to next."):format(Now or 0))
            GetRemote = false; CheatOff = true; MagW = false; Taking = true
            PNB_AdvanceMag()
        end
    elseif ev == "OnDialogRequest" and not GetRemote then
        if not Mag or #Mag == 0 then return false end
        local cur = Mag[Now]
        if not cur then return false end
        if type(v1) == "string" and v1:find("Stock: EMPTY", 1, true) and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
            Log(("Magplant #%d is empty, skipping without remote."):format(Now))
            PNB_AdvanceMag()
        elseif type(v1) == "string" and (v1:find("DISABLED", 1, true) or v1:find("The machine is disabled.", 1, true)) and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
            Log(("Magplant #%d is disabled, skipping."):format(Now))
            PNB_AdvanceMag()
        elseif type(v1) == "string" and v1:find("ACTIVE") and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
            if v1:find("Seed") then
                Log(("Magplant #%d contains seeds, skipping."):format(Now))
                PNB_AdvanceMag()
            else
                SafeSend(2, [[
action|dialog_return
dialog_name|magplant_edit
x|]] .. cur.x .. [[
|
y|]] .. cur.y .. [[
|
buttonClicked|getRemote
]])
            end
        elseif type(v1) == "string" and v1:find("Building mode") and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
            SafeSend(2, [[
action|dialog_return
dialog_name|magplant_edit
x|]] .. cur.x .. [[
|
y|]] .. cur.y .. [[
|
buttonClicked|getRemote
]])
        end
    end
    return false
end

function RUNPNB()
    if not InWorld() then
        Log("`4Please enter a world before running PNB!")
        return false
    end
    Phase = "PNB"
    PTHT = StartCount or 0
    SprayUWS = StartCount or 0
    lastWebhookTime = 0
    RefreshWorldSize()
    WorldName = (GetWorld() and GetWorld().name) or "Unknown"
    Nick = SafeNick()
    Mag = {}
    ScanMag(BackgroundID)
    if #Mag == 0 then
        Log("`7No magplant found! Check BackgroundID = " .. tostring(BackgroundID))
        return false
    end
    PNB_MagTotal = #Mag
    do
        local pnbMag = Mag
        Mag = {}
        ScanMag(PTHTBackgroundID)
        PTHT_MagTotal = #Mag
        Mag = pnbMag
    end
    CheckIgnore = IgnoreOther and 1 or 0
    CheckBuff = AutoBuff and 1 or 0
    CheckRemote = AutoRemote and 1 or 0
    CheckGems = NoGemsDrop and 1 or 0
    Now = 1
    GetRemote = false; CheatOff = false; CheatOn = false
    CheatStopped = true; Ghost = false; MagW = false
    Taking = false; PendingCheatOn = false
    PNB_Done = false
    PNB_MissCount = 0
    PNB_EmptySince = nil
    PNB_Checked = {}
    PNB_AllEmptyAt = nil
    PNB_NextWrench = 0
    PNB_WaitTicks = 0
    ghost = true
    Sleep(1000)
    if AutoBuyCheats then
        Log("Buying cheats...")
        SafeSend(2, [[
action|dialog_return
dialog_name|buycheat
dialog_name|cheats
buttonClicked|1
]])
        Sleep(1000)
    end
    Log("Disabling radio (/radio)")
    SafeSend(2, "action|input\n|text|/radio")
    Sleep(1000)
    CheatTurnOff()
    Log("Starting PNB | World: " .. tostring(WorldName) .. " | Account: " .. tostring(Nick) .. " | Magplants: " .. #Mag)
    Log("Position X: " .. math.floor(pnbX) .. ", Y: " .. math.floor(pnbY) .. " | Vertical: " .. tostring(VerticalPNB) .. " | Mirror: " .. tostring(MirrorPNB))
    Sleep(1000)
    while ScriptRunning and not PNB_Done do
        Sleep(500)
        local ok, err = pcall(AutoPNB)
        if not ok then Log("`4AutoPNB error: " .. tostring(err)) end
        pcall(CheckWebhookTime, "PNB")
    end
    Log("PNB Phase Done. Sending stop state...")
    CheatTurnOff()
    if WebhookEnabled then
        SendNotifyWebhook("PNB DONE - All Magplants Empty", "Switching to PTHT mode", 15158332)
    end
    return true
end

function IsTreeReady(tile)
    if not UseTreeReady then return true, 0, "disabled" end
    if not tile then return false, 0, "no tile" end
    local extra = tile.extra
    if extra and extra.type == 4 then
        if extra.ready == true then return true, 0, "ready" end
        return false, extra.remaining or 0, "growing"
    end
    return false, 0, "no data"
end

function CountHarvestTiles(tiles)
    if not tiles then return 0, 0, 0 end
    local done, ready, waiting = 0, 0, 0
    for _, t in ipairs(tiles) do
        local tile = SafeTile(t.x, t.y)
        if tile then
            if tile.fg == SeedID then
                if IsTreeReady(tile) then ready = ready + 1
                else waiting = waiting + 1 end
            else
                done = done + 1
            end
        end
    end
    return done, ready, waiting
end

function GetTree(int)
    if not InWorld() then return 0 end
    local ok, count = pcall(function()
        local c = 0
        for _, tile in pairs(FarmTiles or {}) do
            local t = SafeTile(tile.x, tile.y)
            local fg = t and t.fg or -1
            if int then
                if fg == SeedID then c = c + 1 end
            else
                if t and fg == 0 then c = c + 1 end
            end
        end
        return c
    end)
    return ok and count or 0
end

function GetFarm()
    local tiles = {}
    for x = MirrorPlant and PlantX or 0, MirrorPlant and 0 or PlantX, MirrorPlant and -10 or 10 do
        for y = MirrorPlant and StartY or PlantY, MirrorPlant and PlantY or StartY, MirrorPlant and 2 or -2 do
            local tile1 = SafeTile(x, y)
            local tile2 = SafeTile(x, y + 1)
            local tilefg = tile1 and tile1.fg or -1
            local tileb = tile2 and tile2.fg or -1
            if 0 ~= tileb and (tilefg == SeedID or 0 == tilefg) then
                table.insert(tiles, { x = x, y = y })
            end
        end
    end
    return tiles
end

function GetHarvest()
    local tiles = {}
    for x = MirrorPlant and PlantX or 0, MirrorPlant and 0 or PlantX, MirrorPlant and -PlantFar or PlantFar do
        for i = 1, 2 do
            for y = MirrorPlant and StartY or PlantY, MirrorPlant and PlantY or StartY, MirrorPlant and 2 or -2 do
                local tile1 = SafeTile(x, y)
                local tile2 = SafeTile(x, y + 1)
                local tilefg = tile1 and tile1.fg or -1
                local tileb = tile2 and tile2.fg or -1
                if 0 ~= tileb and (tilefg == SeedID or 0 == tilefg) then
                    table.insert(tiles, { x = x, y = y })
                end
            end
        end
    end
    return tiles
end

function GetVertical()
    local tiles = {}
    for x = MirrorPlant and PlantX or 0, MirrorPlant and 0 or PlantX, MirrorPlant and -PlantFar or PlantFar do
        for i = 1, 2 do
            for y = MirrorPlant and StartY or PlantY, MirrorPlant and PlantY or StartY, MirrorPlant and 2 or -2 do
                local tile1 = SafeTile(x, y)
                local tile2 = SafeTile(x, y + 1)
                local tilefg = tile1 and tile1.fg or -1
                local tileb = tile2 and tile2.fg or -1
                if 0 ~= tileb and (tilefg == SeedID or 0 == tilefg) then
                    table.insert(tiles, { x = x, y = y })
                end
            end
        end
    end
    return tiles
end

function DoConsume()
    if not Online() then return end
    local cx, cy = MyTile()
    if not cx then return end
    local Lucky = {528, 1056}
    for _, item in pairs(Lucky) do
        SafeRaw({
            type = 3, value = item,
            px = cx, py = cy,
            x = cx * 32, y = cy * 32
        })
        Sleep(500)
    end
    Log(string.format("Auto Consume! On Position X : `2%d, `1Y : `2%d", cx, cy))
end

function CheckConsume()
    if clover then
        local cx, cy = MyTile()
        if not cx then return end
        Log("Lucky buff expired, consuming Clover / Songpyeon...")
        SetPos(cx, cy)
        Sleep(500)
        DoConsume()
    end
end

function AutoTakeConsumables()
    if not TakeUWS then return end
    if SafeTime() < (TakeUWSRetryAt or 0) then return end
    local cid = 12600
    if inv(cid) >= 1 then return end
    local attempts = 0
    Log("UWS is out, going to get more...")
    repeat
        attempts = attempts + 1
        if not InWorld() or not ScriptRunning then return end
        local took = false
        if UseVending then
            Log("Buying UWS from vending at X: " .. tostring(VendingX) .. ", Y: " .. tostring(VendingY))
            TelePath(VendingX, VendingY)
            SafeRaw({ type = 3, value = 32, px = VendingX, py = VendingY, x = VendingX * 32, y = VendingY * 32 })
            Sleep(200)
            SafeSend(2, "action|dialog_return\ndialog_name|vend_edit\nx|" .. VendingX .. "|\ny|" .. VendingY .. "|\nbuttonClicked|pullstock\n\n")
            Sleep(500)
            SafeSend(2, "action|dialog_return\ndialog_name|vend_buyconfirm|\nx|" .. VendingX .. "|\ny|" .. VendingY .. "|\nbuyamount|" .. tostring(VendingBuyAmount) .. "|\n")
            Sleep(DelayTake)
            if inv(cid) > 0 then
                Log("`2Successfully Take UWS!... ID=" .. cid)
                took = true
            end
            if took then break end
        else
            for _, o in pairs(ObjectsList()) do
                if o.id == cid and o.pos then
                    Log("Found UWS on the floor, picking it up...")
                    Sleep(1000)
                    SafeSend(2, "action|respawn\n")
                    Sleep(DelayEntering)
                    TelePath(math.floor(o.pos.x / 32), math.floor(o.pos.y / 32))
                    Sleep(DelayTake)
                    if ghost then SafeSend(2, "action|input\n|text|/ghost") ghost = false end
                    pcall(EditToggle, 'Ghost Fly', false)
                    Sleep(DelayTake)
                    if inv(cid) > 0 then
                        Log("`2Successfully Take UWS!... ID=" .. cid)
                        took = true
                        pcall(EditToggle, 'Ghost Fly', true)
                    end
                    Sleep(2000)
                    if not ghost then SafeSend(2, "action|input\n|text|/ghost") ghost = true end
                    Sleep(DelayTake)
                    break
                end
            end
        end
        if not took then Sleep(1000) end
    until inv(cid) >= 1 or attempts >= (VendingMaxAttempts or 15)
    if inv(cid) < 1 then
        Log("`4Could not get UWS after " .. attempts .. " attempts. Will retry in 5 minutes.")
        TakeUWSRetryAt = SafeTime() + 300
    end
end

function Scanning()
    if not Online() or not ScriptRunning then return end
    if Plant then
        Plant = false
        CheckLand = GetTree(false)
        MissTreeE = MissTree / 10
        if CheckLand <= MissTreeE then
            if UseUWS then
                if inv(12600) <= 0 then
                    if TakeUWS then
                        Log("[INFO] UWS is empty. Auto-taking UWS before harvest...")
                        while inv(12600) <= 0 and ScriptRunning do
                            AutoTakeConsumables()
                            if inv(12600) > 0 then break end
                            LogEvery("uws_wait", 60, "[INFO] Waiting for UWS (auto-take retry cooldown)...")
                            SleepStop(30000)
                        end
                        if not ScriptRunning then return end
                        if inv(12600) <= 0 then
                            Log("[WARN] Cannot obtain UWS. Harvest postponed.")
                            SleepStop(60000)
                            Plant = true
                            return
                        end
                        Log("[INFO] UWS obtained. Resuming harvest.")
                    else
                        Log("[WARN] UWS is empty! Please refill your UWS. Harvest postponed.")
                        local lastWarn = SafeTime()
                        while inv(12600) <= 0 and ScriptRunning do
                            SleepStop(5000)
                            local now = SafeTime()
                            if now - lastWarn >= 120 then
                                lastWarn = now
                                Log("[WARN] Still waiting for UWS to be refilled...")
                            end
                        end
                        if not ScriptRunning then return end
                        Log("[INFO] UWS refilled. Resuming harvest.")
                    end
                end
                SprayUWS = SprayUWS + 1
                Log(("Planting finished (empty tiles left: %d). Using UWS #%d..."):format(CheckLand, SprayUWS))
                SafeSend(2, "action|dialog_return\ndialog_name|ultraworldspray")
                if AutoRespawn then
                    Log("Respawning after UWS...")
                    SafeSend(2, "action|respawn\n")
                else
                    TelePath(0, PlantY)
                end
                Sleep(500)
                if LoopBuyCheats then
                    Log("Buying cheats...")
                    SafeSend(2, [[
action|dialog_return
dialog_name|buycheat
dialog_name|cheats
buttonClicked|1
]])
                end
                SleepStop(DelayUWS)
                Harvest = true
            else
                Log(("Planting finished (empty tiles left: %d). Waiting for trees to grow (no UWS)..."):format(CheckLand))
                if AutoRespawn then
                    Log("Respawning...")
                    SafeSend(2, "action|respawn\n")
                    SleepStop(3000)
                else
                    TelePath(199, PlantY)
                end
                SleepStop(DelayUWS)
                Plant = true
            end
        else
            Plant = true
        end
        SleepStop(MirrorPlant and 2000 or 500)
    elseif Harvest then
        local totalH = #HarvestTiles
        local done, ready, waiting = CountHarvestTiles(HarvestTiles)
        if done < totalH then
            LogEvery("harvest_status", 5,
                ("[Harvest] Result: %d/%d done, %d still growing (switching to Plant)")
                :format(done, totalH, waiting))
        else
            Log("[Harvest] All tiles harvested.")
        end
        Harvest = false
        Plant = true
        SleepStop(MirrorPlant and 2000 or 500)
    end
end

function GetRemoteFn()
    if not Online() or not ScriptRunning then return end
    if not Mag or not Mag[Now] then return end
    local m = Mag[Now]
    LogOnce("takeremote", ("Taking remote from Magplant #%d/%d at X: %d, Y: %d"):format(Now, #Mag, m.x, m.y))
    TelePath(m.x, m.y)
    Sleep(200)
    SafeRaw({
        type = 3, value = 32,
        px = m.x, py = m.y,
        x = m.x * 32, y = m.y * 32
    })
    Sleep(500)
    if TakeRemote then
        TakeRemote = false
        SafeSend(2, [[
action|dialog_return
dialog_name|magplant_edit
x|]] .. m.x .. [[
|
y|]] .. m.y .. [[
|
buttonClicked|getRemote]])
        Sleep(1000)
    end
end

rangeTrigger = 500
function MoveAboveAndWait(tx, ty, rg, timeout_ms)
    timeout_ms = timeout_ms or 5000
    local sleep_interval = 200
    if type(TelePath) == "function" then
        pcall(function() TelePath(tx, ty - 1) end)
    end
    local waited = 0
    while waited < timeout_ms and InWorld() do
        Sleep(sleep_interval)
        waited = waited + sleep_interval
        local lx, ly = MyTile()
        if lx then
            if lx == tx and (ly == ty - 1 or ly == ty) then return true end
        end
    end
    return false
end

function PTHT_ProceedTile(tile)
    local tileinfo = SafeTile(tile.x, tile.y)
    local tilefg1 = tileinfo and tileinfo.fg or -1
    local canAct = false

    if Plant and tilefg1 == 0 then
        canAct = true
    elseif Harvest and tilefg1 == SeedID then
        local isReady, remaining, status = IsTreeReady(tileinfo)
        if isReady then
            canAct = true
        else
            LogEvery("notready_" .. tile.x .. "_" .. tile.y, 60,
                string.format("[Tree] (%d,%d) not ready [%s], %ds left",
                    tile.x, tile.y, status, remaining))
        end
    end

    if not canAct then return false end

    TelePath(tile.x, tile.y)
    Sleep(Plant and DelayPlant or DelayHarvest)
    tileinfo = SafeTile(tile.x, tile.y)
    tilefg1 = tileinfo and tileinfo.fg or -1

    local stillValid = false
    if Plant and tilefg1 == 0 then
        stillValid = true
    elseif Harvest and tilefg1 == SeedID then
        if IsTreeReady(tileinfo) then stillValid = true end
    end

    if stillValid then
        SafeRaw({ state = 32, x = tile.x * 32, y = tile.y * 32 })
        Sleep(10)
        SafeRaw({
            type = 3,
            value = Plant and 5640 or 18,
            state = 32,
            x = tile.x * 32,
            y = tile.y * 32,
            px = tile.x,
            py = tile.y
        })
        Sleep(20)
    end
    return true
end

function Loop()
    if not Online() or not ScriptRunning then return end
    wrenchMe()
    Sleep(100)
    if AutoRespawn and not Harvest and not RemoteEmpty then
        Log("Respawning (Auto Respawn)...")
        SafeSend(2, "action|respawn\n")
        Sleep(3000)
    end
    if TakeUWS then AutoTakeConsumables() end
    if ConsumeLucky and not Plant then CheckConsume() end
    if Ghost then
        Log("Toggling ghost mode (/ghost)")
        SafeSend(2, "action|input\n|text|/ghost")
        Ghost = false
    end
    local tiles_list = (Plant and VerticalTiles) or HarvestTiles
    if not tiles_list or #tiles_list == 0 then
        Scanning()
        return
    end
    local cols = {}
    for _, t in ipairs(tiles_list) do
        cols[t.x] = cols[t.x] or {}
        table.insert(cols[t.x], { x = t.x, y = t.y })
    end
    local x_keys = {}
    for x, _ in pairs(cols) do table.insert(x_keys, x) end
    table.sort(x_keys)
    if MirrorPlant then
        table.sort(x_keys, function(a, b) return a > b end)
    end
    local sent_tiles = {}
    for col_idx, x in ipairs(x_keys) do
        if not Online() or RemoteEmpty or not ScriptRunning then return end
        local col_tiles = cols[x]
        table.sort(col_tiles, function(a, b) return a.y < b.y end)
        local ordered = {}
        local seen_local = {}
        local direction_down = Harvest and false or (col_idx % 2 == 0)
        if direction_down then
            for i = 1, #col_tiles do
                local ky = col_tiles[i].x .. "," .. col_tiles[i].y
                if not seen_local[ky] then
                    seen_local[ky] = true
                    ordered[#ordered + 1] = col_tiles[i]
                end
            end
        else
            for i = #col_tiles, 1, -1 do
                local ky = col_tiles[i].x .. "," .. col_tiles[i].y
                if not seen_local[ky] then
                    seen_local[ky] = true
                    ordered[#ordered + 1] = col_tiles[i]
                end
            end
        end
        if Plant then
            CheckLand = GetTree(false)
            MissTreeE = MissTree / 10
            if CheckLand <= MissTreeE then
                Scanning()
                Log("MissTree Reached! Scanning...")
                Sleep(1000)
                return
            end
        end
        local modeNow = Plant and "P" or "H"
        if last_col ~= x or last_mode ~= modeNow then
            local startY = direction_down and ordered[1].y or ordered[#ordered].y
            Log(string.format("%s At Position X:`2 %d`1 Y:`2 %d", Plant and "Planting" or "Harvesting", x, startY))
            last_col = x
            last_mode = modeNow
        end
        for _, tile in ipairs(ordered) do
            if not Online() or RemoteEmpty or not ScriptRunning then return end
            if pendingcheat and Harvest then
                pendingcheat = false
                Sleep(2000)
                Log("Re-applying cheat settings after buying cheats...")
                SafeSend(2, [[
action|dialog_return
dialog_name|cheats
check_gems|1
check_autoremote|]] .. (CheckRemote or 0) .. [[

check_lonely|]] .. (CheckLonely or 0) .. [[
]])
                return
            end
            if PauseAfterKick then
                PauseAfterKick = false
                Log("Pausing after kick...")
                return
            end
            local key = tile.x .. "," .. tile.y
            if not sent_tiles[key] then
                PTHT_ProceedTile(tile)
                sent_tiles[key] = true
            end
            if MagplantIsEmpty >= 30 then
                Log(("Magplant #%d is empty, switching to the next one."):format(Now or 0))
                MagplantIsEmpty = 0
                Now = Now < #Mag and Now + 1 or 1
                RemoteEmpty = true
                return
            end
        end
    end

    if not InWorld() then return end
    Scanning()
    if Plant and PTHT ~= SprayUWS then
        if UseUWS then
            PTHT = PTHT + 1
            Log("Progress: `b[`1" .. PTHT .. "`0/`1" .. TotalPTHT .. "`b]")
        end
    end
end

local function onvariantPTHT_impl(var)
    local ev = var[0]
    local v1 = type(var[1]) == "string" and var[1] or ""
    local v2 = type(var[2]) == "string" and var[2] or ""
    if not InWorld() then return false end
    if v1:find("backpack slots.") then
        if v1:find("Ghost in the shell") then Ghost = false else Ghost = true end
        if v1:find("Lucky!") then clover = false else clover = true end
        if v1:find("Cheater") then cheat = false else cheat = true end
        LogEvery("status", 20, ("Buff status: Ghost=%s, Lucky=%s, Cheater=%s"):format(
            Ghost and "OFF" or "ON", clover and "OFF" or "ON", cheat and "OFF" or "ON"))
        return false
    elseif (ev == "OnConsoleMessage" and v1:find("boringness.")) or cheat then
        LogEvery("buycheat", 30, "Cheat expired, buying cheats...")
        SafeSend(2, [[
action|dialog_return
dialog_name|buycheat
dialog_name|cheats
buttonClicked|1
]])
        cheat = false
        pendingcheat = true
    elseif ev == "OnConsoleMessage" and v1:find("Cheater") then
        SafeSend(2, [[
action|dialog_return
dialog_name|cheats
check_gems|1
check_autoremote|]] .. (CheckRemote or 0) .. [[

check_lonely|]] .. (CheckLonely or 0) .. [[
]])
    elseif ev == "OnTalkBubble" and v2:find("The MAGPLANT 5000 is empty") then
        MagplantIsEmpty = (MagplantIsEmpty or 0) + 6
    elseif ev == "OnTalkBubble" and v2:find("You received a MAGPLANT 5000 Remote") then
        Log(("Remote received from Magplant #%d"):format(Now or 0))
        ResetLogOnce("takeremote")
        MagplantIsEmpty = 0
        GetRemoteIs = true
    elseif ev == "OnDialogRequest" and RemoteEmpty then
        if v1:find("Stock: EMPTY", 1, true) then
            Log(("Magplant #%d is empty, switching to the next one."):format(Now or 0))
            Now = Now < #Mag and Now + 1 or 1
            TakeRemote = false
            return false
        end
        local seedName = SeedID and GetItemNameById and GetItemNameById(SeedID) or nil
        local hasSeed = v1:find("Seed") or v1:find("ACTIVE") or v1:find("Building mode") or
            (seedName and seedName ~= "" and v1:find(seedName, 1, true))
        if v1:find("The machine is disabled.") then
            Log(("Magplant #%d is disabled, skipping."):format(Now or 0))
            Now = Now < #Mag and Now + 1 or 1
        elseif hasSeed then
            TakeRemote = true
        else
            Log(("Magplant #%d has no seeds, skipping."):format(Now or 0))
            Now = Now < #Mag and Now + 1 or 1
        end
    elseif ev == "OnConsoleMessage" and v1:find("for cheating of type:") then
        if v1:find(Nick or "", 1, true) then
            PauseAfterKick = true
            Kicked = (Kicked or 0) + 1
            Log("`4Kicked for cheating (speedhack). Count: " .. tostring(Kicked))
            if Kicked >= 2 then
                Kicked = 0
                Log("`4Warning! You always get speedhack, please set DelayPlant higher")
            end
        end
    end
    return false
end

function onvariantPTHT(var)
    local ok, res = pcall(onvariantPTHT_impl, var)
    if not ok then
        Log("`4onvariantPTHT error: " .. tostring(res))
        return false
    end
    return res
end

function onvariant(var)
    if Phase == "PNB" then
        local ok, res = pcall(onvariantPNB, var)
        if not ok then Log("`4onvariantPNB error: " .. tostring(res)) end
        return false
    end
    return onvariantPTHT(var)
end

function RecalPlantXY()
    RefreshWorldSize()
    if TileExists(209, 0) then PlantX = 210
    elseif TileExists(199, 0) then PlantX = 200
    elseif TileExists(149, 0) then PlantX = 150
    elseif TileExists(99, 0) then PlantX = 100
    elseif TileExists(29, 0) then PlantX = 30
    else PlantX = WORLD_W or 199 end
    PlantX = MirrorPlant and (PlantX - 1) or (PlantX - PlantFar)

    local ty = (PlantY % 2 == 0) and 20 or 21
    local chk = SafeTile(20, ty)
    local chkfg = chk and chk.fg or -1
    if not (chkfg == 0 or chkfg == SeedID) then
        PlantY = PlantY - 1
        StartY = (PlantY % 2 == 0) and 0 or 1
    end
    FarmTiles = GetFarm()
    HarvestTiles = GetHarvest()
    VerticalTiles = GetVertical()
    Log("Farm setup | PlantX: " .. PlantX .. " | PlantY: " .. PlantY .. " | StartY: " .. StartY ..
        " | PlantFar: " .. tostring(PlantFar) .. " | Farm tiles: " .. #FarmTiles ..
        " | Harvest tiles: " .. #HarvestTiles)
end

function Entering()
    if not InWorld() then
        Log("`4Disconnected! Reconnecting...")
        SleepStop(2300)
        if not JoinMainWorld(10) then return end
        if not ScriptRunning then return end
        Log("`2Successfully Join World")
        wrenchMe()
        SleepStop(1400)
        Ghost = false
        clover = false
        cheat = false
        pendingcheat = false
        PauseAfterKick = false
        MagplantIsEmpty = 0
        GetRemoteIs = false
        RemoteEmpty = true
        PendingLoop = false
        last_col = nil
        last_mode = nil
        ResetLogOnce("takeremote")
        if Radio then
            SafeSend(2, "action|input\n|text|/radio")
            SleepStop(2000)
        end
    end
    local okW, w = pcall(GetWorld)
    if okW and w ~= nil and WorldName then
        local cur = tostring(w.name or ""):upper()
        if cur ~= "" and cur ~= tostring(WorldName):upper() then
            Log("`4Invalid World. Going back to " .. tostring(WorldName))
            SleepStop(2300)
            if not JoinMainWorld(10, true) then return end
            if not ScriptRunning then return end
            Log("`2Successfully Join World")
            wrenchMe()
            SleepStop(1400)
            RemoteEmpty = true
            GetRemoteIs = false
            PendingLoop = false
            last_col = nil
            last_mode = nil
        end
    end
    if Ghost then
        Log("Toggling ghost mode (/ghost)")
        SafeSend(2, "action|input\n|text|/ghost")
        Sleep(100)
        wrenchMe()
    end
    if RemoteEmpty then
        Sleep(800)
        if not GetRemoteIs then
            GetRemoteFn()
        else
            GetRemoteIs = false
            RemoteEmpty = false
            PendingLoop = true
        end
    end
    if AutoRespawn and PendingLoop then
        SafeChange("[C] Modfly", false)
        SafeChange("[C] Modfly v2", false)
        if MoveAboveAndWait(PointX, PointY, rangeTrigger, 5000) then
            Log("Arrived at CheckPoint: enabling Loop PTHT.")
            PendingLoop = false
            Sleep(1000)
            SafeChange("[C] Modfly", true)
        else
            if InWorld() then
                Log("Finding CheckPoint XY.. (failed to arrive)")
                Sleep(2000)
            end
        end
    end
    Loop()
end

function RUNPTHT()
    if not InWorld() then
        Log("`4Please enter a world before running PTHT!")
        return false
    end
    Phase = "PTHT"
    lastWebhookTime = 0
    WorldName = (GetWorld() and GetWorld().name) or "Unknown"
    Nick = SafeNick()

    if PlantY == 0 then
        local _, y = MyTile()
        PlantY = y or 0
        Log("Auto-set PlantY to " .. tostring(PlantY))
    end
    PlantFar = UseMRAY and 10 or 1
    StartY = (0 == (PlantY or 0) % 2) and 0 or 1

    if SeedID == 0 or not SeedID then
        Log("`4SeedID is empty! Set SeedID first.")
        return false
    end
    Log("Tree ID: " .. tostring(SeedID) .. " (" .. GetItemNameById(SeedID) .. ")")

    Mag = {}
    ScanMag(PTHTBackgroundID)
    if #Mag == 0 then
        Log("`7No PTHT magplant found! Check PTHTBackgroundID = " .. tostring(PTHTBackgroundID))
        return false
    end
    PTHT_MagTotal = #Mag
    do
        local pthtMag = Mag
        Mag = {}
        ScanMag(BackgroundID)
        PNB_MagTotal = #Mag
        Mag = pthtMag
    end

    CheckLonely = Lonely and 1 or 0
    CheckRemote = AutoRemote and 1 or 0
    RecalPlantXY()
    if #FarmTiles == 0 then
        Log("`4No farm tiles found. Check PlantY / SeedID / world.")
        return false
    end

    SprayUWS = StartCount
    PTHT = StartCount
    PTHT_CycleStart = SafeTime()
    RemoteEmpty = true
    GetRemoteIs = false
    TakeRemote = false
    PendingLoop = false
    Harvest = true
    Plant = false
    Ghost = false
    ghost = true
    MagplantIsEmpty = 0
    Kicked = 0
    pendingcheat = false
    PauseAfterKick = false
    last_col = nil
    last_mode = nil
    Now = 1

    Log("`8Please Wait A Moment...")
    Sleep(200)
    if AutoBuyCheatsPTHT then
        Log("Buying cheats...")
        SafeSend(2, [[
action|dialog_return
dialog_name|buycheat
dialog_name|cheats
buttonClicked|1
]])
        Sleep(2000)
    end
    Sleep(2000)
    SafeSend(2, [[
action|dialog_return
dialog_name|cheats
check_gems|1
check_autoremote|]] .. CheckRemote .. [[

check_lonely|]] .. CheckLonely .. [[
]])
    Sleep(2000)
    if Radio then
        Log("Enabling radio (/radio)")
        SafeSend(2, "action|input\n|text|/radio")
    end
    Log("Starting PTHT | World: " .. tostring(WorldName) .. " | Account: " .. tostring(Nick) ..
        " | Magplants: " .. #Mag .. " | Start: " .. tostring(StartCount) .. "/" .. tostring(TotalPTHT))
    Log("UWS: " .. (UseUWS and "ON" or "OFF") .. " | TakeUWS: " .. tostring(TakeUWS) ..
        " | UseVending: " .. tostring(UseVending) .. " | Vending: (" .. tostring(VendingX) .. "," .. tostring(VendingY) ..
        ") | Mirror: " .. tostring(MirrorPlant) .. " | AutoRespawn: " .. tostring(AutoRespawn))
    Sleep(DelayEntering)
    Scanning()
    Log("Scanning...")
    Sleep(200)

    while ScriptRunning and PTHT < TotalPTHT do
        local okLoop, errLoop = pcall(Entering)
        if not okLoop then
            Log("`4Loop error: " .. tostring(errLoop))
            Sleep(2000)
        end
        if ScriptRunning and PTHT >= TotalPTHT then break end
        pcall(CheckWebhookTime, "PTHT")
        Sleep(100)
    end
    Log("ALL PTHT TOTAL " .. tostring(PTHT) .. " / " .. tostring(TotalPTHT) .. " IS DONE!")
    if WebhookEnabled then
        local doneText = tostring(PTHT) .. " / " .. tostring(TotalPTHT) .. " PTHT finished"
        if not StopAfterPTHT and Mode == "ROTASI" then
            doneText = doneText .. ". Switching to PNB mode"
        end
        SendNotifyWebhook("PTHT DONE", doneText, 3066993)
    end
    return true
end

function RunRotasi()
    pcall(function() RemoveHooks() end)
    if type(AddHook) == "function" then pcall(AddHook, "OnVariant", "onvariant", onvariant) end
    EPS_AddMenuHook()
    while ScriptRunning do
        if RotasiFirst == "PTHT" and not RotasiFirstDone then
            RotasiFirstDone = true
            RUNPTHT()
            if StopAfterPTHT then break end
        else
            RUNPNB()
            RUNPTHT()
            if StopAfterPTHT then break end
        end
        Log("Switching back to PNB mode...")
        TextOverlay("`9[EPSHAX] `1Switching To PNB Mode...")
        Sleep(1000)
    end
end

ScriptRunning = false
RotasiFirstDone = false
EPS_MENU_ON = true
EPS_START = false
EPS_RUNNING = false
EPS_RAN = false
EPS_LAST_STATUS = ""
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
        pcall(AddHook, "OnUI", "epshaxmenu", EPS_MenuHook)
    end
end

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

local function epsCheckValue(id, value)
    if type(value) == "boolean" then return value end
    if type(value) == "number" then return value ~= 0 end
    if type(UI) == "table" and type(UI.Get) == "function" then
        local ok, snap = pcall(UI.Get, id)
        if ok and type(snap) == "table" and snap.value ~= nil then return snap.value and true or false end
    end
    return nil
end

EPS_ACTION = nil

EPS_TOGGLES_PTHT = {
    {id = "UseUWS", label = "Use UWS", get = function() return UseUWS end, set = function(v) UseUWS = v end},
    {id = "TakeUWS", label = "Auto Take UWS", get = function() return TakeUWS end, set = function(v) TakeUWS = v end},
    {id = "UseVending", label = "Buy UWS From Vending", get = function() return UseVending end, set = function(v) UseVending = v end},
    {id = "AutoRespawn", label = "Auto Respawn", get = function() return AutoRespawn end, set = function(v) AutoRespawn = v end},
    {id = "MirrorPlant", label = "Mirror Plant (2nd Acc)", get = function() return MirrorPlant end, set = function(v) MirrorPlant = v end},
    {id = "ConsumeLucky", label = "Auto Consume Lucky", get = function() return ConsumeLucky end, set = function(v) ConsumeLucky = v end},
    {id = "Radio", label = "Auto Radio", get = function() return Radio end, set = function(v) Radio = v end},
    {id = "Lonely", label = "Lonely (Ignore Others)", get = function() return Lonely end, set = function(v) Lonely = v end},
    {id = "AutoBuyCheatsPTHT", label = "Auto Buy Cheats PTHT", get = function() return AutoBuyCheatsPTHT end, set = function(v) AutoBuyCheatsPTHT = v end},
    {id = "LoopBuyCheats", label = "Loop Buy Cheats", get = function() return LoopBuyCheats end, set = function(v) LoopBuyCheats = v end},
    {id = "UseMRAY", label = "Use MRAY", get = function() return UseMRAY end, set = function(v) UseMRAY = v end},
    {id = "UseTreeReady", label = "Use Tree Ready", get = function() return UseTreeReady end, set = function(v) UseTreeReady = v end},
}

EPS_TOGGLES_PNB = {
    {id = "AutoBuff", label = "Auto Buff", get = function() return AutoBuff end, set = function(v) AutoBuff = v end},
    {id = "AutoRemote", label = "Auto Magplant Remote", get = function() return AutoRemote end, set = function(v) AutoRemote = v end},
    {id = "AutoBuyCheats", label = "Auto Buy Cheats PNB", get = function() return AutoBuyCheats end, set = function(v) AutoBuyCheats = v end},
    {id = "NoGemsDrop", label = "No Gems Drop", get = function() return NoGemsDrop end, set = function(v) NoGemsDrop = v end},
    {id = "IgnoreOther", label = "Ignore Other", get = function() return IgnoreOther end, set = function(v) IgnoreOther = v end},
    {id = "SuckBgems", label = "Suck Black Gems", get = function() return SuckBgems end, set = function(v) SuckBgems = v end},
    {id = "TakeMagFromBehind", label = "Take Mag From Behind", get = function() return TakeMagFromBehind end, set = function(v) TakeMagFromBehind = v end},
    {id = "VerticalPNB", label = "Vertical PNB", get = function() return VerticalPNB end, set = function(v) VerticalPNB = v end},
    {id = "MirrorPNB", label = "Mirror PNB", get = function() return MirrorPNB end, set = function(v) MirrorPNB = v end},
    {id = "ConvertBGL", label = "Convert Gems To BGL", get = function() return ConvertBGL end, set = function(v) ConvertBGL = v end},
    {id = "ConvertDLBGL", label = "Convert Gems To DL", get = function() return ConvertDLBGL end, set = function(v) ConvertDLBGL = v end},
    {id = "AutoBuyWL", label = "Auto Buy World Lock", get = function() return AutoBuyWL end, set = function(v) AutoBuyWL = v end},
}

EPS_TOGGLES_EXTRA = {
    {id = "ConsumeArroz", label = "Auto Consume Arroz", get = function() return ConsumeArroz end, set = function(v) ConsumeArroz = v end},
    {id = "ConsumeClover", label = "Auto Consume Clover", get = function() return ConsumeClover end, set = function(v) ConsumeClover = v end},
    {id = "ConsumeSongpyeon", label = "Auto Consume Songpyeon", get = function() return ConsumeSongpyeon end, set = function(v) ConsumeSongpyeon = v end},
    {id = "AutoDonate", label = "Auto Donate", get = function() return AutoDonate end, set = function(v) AutoDonate = v end},
}

EPS_TOGGLES_RUN = {
    {id = "StopAfterPTHT", label = "Stop After PTHT", get = function() return StopAfterPTHT end, set = function(v) StopAfterPTHT = v end},
}

EPS_STEPS = {
    {id = "TotalPTHT", label = "Total PTHT", step = 100, min = 0, get = function() return TotalPTHT end, set = function(v) TotalPTHT = v end},
    {id = "StartCount", label = "Start Count", step = 10, min = 0, get = function() return StartCount end, set = function(v) StartCount = v end},
    {id = "MaxGems", label = "Max Gems", step = 500000, min = 0, get = function() return MaxGems end, set = function(v) MaxGems = v end},
    {id = "DelayPlant", label = "Delay Plant (ms)", step = 25, min = 0, get = function() return DelayPlant end, set = function(v) DelayPlant = v end},
    {id = "DelayHarvest", label = "Delay Harvest (ms)", step = 50, min = 0, get = function() return DelayHarvest end, set = function(v) DelayHarvest = v end},
    {id = "DelayUWS", label = "Delay UWS (ms)", step = 500, min = 0, get = function() return DelayUWS end, set = function(v) DelayUWS = v end},
    {id = "MissTree", label = "Max Miss Tree", step = 50, min = 0, get = function() return MissTree end, set = function(v) MissTree = v end},
    {id = "VendingBuyAmount", label = "Vending Buy Amount", input = true, min = 1, get = function() return VendingBuyAmount end, set = function(v) VendingBuyAmount = v end},
    {id = "VendingMaxAttempts", label = "Vending Max Attempts", input = true, min = 1, get = function() return VendingMaxAttempts end, set = function(v) VendingMaxAttempts = v end},
}

EPS_STEPS_POS = {
    {id = "BackgroundID", label = "PNB Magplant BG ID", input = true, min = 0, get = function() return BackgroundID end, set = function(v) BackgroundID = v end},
    {id = "PTHTBackgroundID", label = "PTHT Magplant BG ID", input = true, min = 0, get = function() return PTHTBackgroundID end, set = function(v) PTHTBackgroundID = v end},
    {id = "WebhookUrl", label = "Webhook URL", text = true, get = function() return WebhookUrl end, set = function(v) WebhookUrl = v end},
}

EPS_POS = {
    {id = "pnb", label = "PNB", get = function() return tostring(pnbX) .. ", " .. tostring(pnbY) end},
    {id = "phone", label = "Telephone", get = function() return tostring(TelX) .. ", " .. tostring(TelY) end},
    {id = "vending", label = "Vending", get = function() return tostring(VendingX) .. ", " .. tostring(VendingY) end},
    {id = "planty", label = "Plant Y", get = function() return tostring(PlantY) end},
    {id = "check", label = "Checkpoint", get = function() return tostring(PointX) .. ", " .. tostring(PointY) end},
    {id = "donate", label = "Donate", get = function() return tostring(DonateX) .. ", " .. tostring(DonateY) end},
}

function EPS_BuildMenu()
    if not EPS_HAS_UI then return end
    UI.Window("eps_menu", {title = "EPSHAX ROTASI MENU", width = 430, height = 610})
    if UI.BeginTabBar("eps_tabs", {parent = "eps_menu"}) then
        if UI.BeginTabItem("eps_tab_run", {text = "Run"}) then
            UI.Text("tx_mode", {text = "Mode: " .. tostring(Mode)})
            UI.SameLine("sl_mode", {})
            UI.Button("btn_mode", {text = "Change Mode"})
            UI.Text("tx_first", {text = "First: " .. tostring(RotasiFirst)})
            UI.SameLine("sl_first", {})
            UI.Button("btn_first", {text = "Change First"})
            UI.Separator("eps_sep_run", {})
            for _, t in ipairs(EPS_TOGGLES_RUN) do epsToggle(t) end
            UI.EndTabItem()
        end
        if UI.BeginTabItem("eps_tab_ptht", {text = "PTHT"}) then
            for _, t in ipairs(EPS_TOGGLES_PTHT) do epsToggle(t) end
            UI.EndTabItem()
        end
        if UI.BeginTabItem("eps_tab_pnb", {text = "PNB"}) then
            for _, t in ipairs(EPS_TOGGLES_PNB) do epsToggle(t) end
            UI.EndTabItem()
        end
        if UI.BeginTabItem("eps_tab_extra", {text = "Extra"}) then
            for _, t in ipairs(EPS_TOGGLES_EXTRA) do epsToggle(t) end
            UI.Separator("eps_sep_extra", {})
            for _, st in ipairs(EPS_STEPS) do epsStep(st) end
            UI.EndTabItem()
        end
        if UI.BeginTabItem("eps_tab_pos", {text = "Pos"}) then
            for _, p in ipairs(EPS_POS) do epsPos(p) end
            UI.Separator("eps_sep_pos", {})
            for _, st in ipairs(EPS_STEPS_POS) do epsStep(st) end
            UI.EndTabItem()
        end
        UI.EndTabBar()
    end
    UI.Separator("eps_sep1", {parent = "eps_menu"})
    UI.Button("btn_start", {parent = "eps_menu", text = "START ROTASI", width = 150})
    UI.SameLine("sl_start", {parent = "eps_menu"})
    UI.Button("btn_stop", {parent = "eps_menu", text = "STOP", width = 90})
    UI.Text("eps_status", {parent = "eps_menu", text = "Status: Idle"})
    UI.Progress("eps_progress", {parent = "eps_menu", text = "", value = 0})
    UI.Window("eps_bar", {title = "EPSHAX", width = 120, height = 64, visible = false})
    UI.Button("eps_open", {parent = "eps_bar", text = "MENU"})
end

function EPS_DoAction()
    local a = EPS_ACTION
    EPS_ACTION = nil
    if not a then return end
    EPS_CONFIG_DIRTY = true
    local x, y = EPS_Here()
    if not x then return end
    if a == "pnb" then
        pnbX = x
        pnbY = y
        EPS_Set("tx_pos_pnb", {text = EPS_PosText(EPS_POS[1])})
    elseif a == "phone" then
        TelX = x
        TelY = y
        EPS_Set("tx_pos_phone", {text = EPS_PosText(EPS_POS[2])})
    elseif a == "vending" then
        VendingX = x
        VendingY = y
        EPS_Set("tx_pos_vending", {text = EPS_PosText(EPS_POS[3])})
    elseif a == "planty" then
        PlantY = y
        EPS_Set("tx_pos_planty", {text = EPS_PosText(EPS_POS[4])})
    elseif a == "check" then
        PointX = x
        PointY = y
        EPS_Set("tx_pos_check", {text = EPS_PosText(EPS_POS[5])})
    elseif a == "donate" then
        DonateX = x
        DonateY = y
        EPS_Set("tx_pos_donate", {text = EPS_PosText(EPS_POS[6])})
    end
end

EPS_CONFIG_DIRTY = false

local function epsScriptPath()
    if type(debug) == "table" and type(debug.getinfo) == "function" then
        local ok, info = pcall(debug.getinfo, 2, "S")
        if ok and type(info) == "table" and type(info.source) == "string" then
            local src = info.source
            if src:sub(1, 1) == "@" then return src:sub(2) end
            if #src < 300 and src:lower():match("%.lua$") then return src end
        end
    end
    return nil
end

local function epsLuaValue(v)
    local t = type(v)
    if t == "boolean" then return v and "true" or "false" end
    if t == "number" then
        if v == math.floor(v) and math.abs(v) < 1e15 then return string.format("%d", v) end
        return tostring(v)
    end
    if t == "string" then return string.format("%q", v) end
    return nil
end

local function epsGlobal(name)
    local f = loadstring or load
    if type(f) ~= "function" then return nil end
    local chunk = f("return " .. name)
    if not chunk then return nil end
    local ok, v = pcall(chunk)
    if ok then return v end
    return nil
end

local function epsCollectValues()
    local values = {}
    local lists = { "EPS_TOGGLES", "EPS_TOGGLES_EXTRA", "EPS_TOGGLES_PTHT", "EPS_TOGGLES_PNB", "EPS_TOGGLES_RUN", "EPS_STEPS", "EPS_STEPS_POS" }
    for _, key in ipairs(lists) do
        local list = epsGlobal(key)
        if type(list) == "table" then
            for _, e in ipairs(list) do
                if type(e) == "table" and type(e.id) == "string" and type(e.get) == "function" then
                    local ok, v = pcall(e.get)
                    if ok then values[e.id] = v end
                end
            end
        end
    end
    for _, name in ipairs({ "Mode", "RotasiFirst", "pnbX", "pnbY", "TelX", "TelY", "DonateX", "DonateY", "VendingX", "VendingY", "PlantY", "PointX", "PointY" }) do
        local v = epsGlobal(name)
        if v ~= nil then values[name] = v end
    end
    return values
end

local function epsUpdateConfigText(text, values)
    local out = {}
    local seen = {}
    for raw in (text .. "\n"):gmatch("(.-)\n") do
        local line = raw
        local name = line:match("^([%a_][%w_]*)%s*=")
        if name and not seen[name] and values[name] ~= nil then
            local sv = epsLuaValue(values[name])
            if sv ~= nil then
                line = name .. " = " .. sv
                seen[name] = true
            end
        end
        out[#out + 1] = line
    end
    return table.concat(out, "\n")
end

function EPS_SaveConfig()
    if not EPS_CONFIG_DIRTY then return end
    EPS_CONFIG_DIRTY = false
    local path = epsScriptPath()
    if not path then return end
    if type(io) ~= "table" or type(io.open) ~= "function" then return end
    local f = io.open(path, "r")
    if not f then return end
    local text = f:read("*a")
    f:close()
    if type(text) ~= "string" or text == "" then return end
    local newText = epsUpdateConfigText(text, epsCollectValues())
    if newText == text then return end
    local w = io.open(path, "w")
    if not w then return end
    w:write(newText)
    w:close()
end

function EPS_Refresh()
    pcall(EPS_SaveConfig)
    local text, prog
    if EPS_RUNNING then
        if Phase == "PNB" then
            local mags = (type(Mag) == "table") and #Mag or 0
            local now = tonumber(Now) or 0
            text = "Running PNB | Magplant: " .. tostring(now) .. "/" .. tostring(mags) .. " | Gems: " .. tostring(FDot(GetGems()))
            prog = (mags > 0) and math.max(0, math.min(1, now / mags)) or 0
        else
            local cur = tonumber(PTHT) or 0
            local tot = tonumber(TotalPTHT) or 0
            local okU, uws = pcall(inv, 12600)
            text = "Running PTHT | PTHT: " .. tostring(cur) .. "/" .. tostring(tot) .. " | UWS: " .. tostring(okU and uws or 0)
            prog = (tot > 0) and math.max(0, math.min(1, cur / tot)) or 0
        end
    else
        text = "Status: Idle"
        prog = 0
    end
    if text ~= EPS_LAST_STATUS then
        EPS_LAST_STATUS = text
        EPS_Set("eps_status", {text = text})
        EPS_Set("eps_progress", {value = prog})
    end
end

function EPS_OnUI(id, event, value)
    if type(id) ~= "string" then return end
    EPS_CONFIG_DIRTY = true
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
    elseif id == "btn_mode" then
        if Mode == "ROTASI" then Mode = "PNB"
        elseif Mode == "PNB" then Mode = "PTHT"
        else Mode = "ROTASI" end
        EPS_Set("tx_mode", {text = "Mode: " .. tostring(Mode)})
    elseif id == "btn_first" then
        RotasiFirst = (RotasiFirst == "PNB") and "PTHT" or "PNB"
        EPS_Set("tx_first", {text = "First: " .. tostring(RotasiFirst)})
    elseif id:sub(1, 3) == "cb_" then
        local t = EPS_Find(EPS_TOGGLES_PTHT, id:sub(4)) or EPS_Find(EPS_TOGGLES_PNB, id:sub(4)) or
            EPS_Find(EPS_TOGGLES_EXTRA, id:sub(4)) or EPS_Find(EPS_TOGGLES_RUN, id:sub(4))
        if t then
            local b = epsCheckValue(id, value)
            if b ~= nil then
                t.set(b)
                if t.id == "IgnoreOther" then CheckIgnore = IgnoreOther and 1 or 0 end
                if t.id == "Lonely" then CheckLonely = Lonely and 1 or 0 end
                if t.id == "AutoRemote" then CheckRemote = AutoRemote and 1 or 0 end
                if t.id == "NoGemsDrop" then CheckGems = NoGemsDrop and 1 or 0 end
            end
        end
    elseif id:sub(1, 3) == "dc_" or id:sub(1, 3) == "ic_" then
        local st = EPS_Find(EPS_STEPS, id:sub(4)) or EPS_Find(EPS_STEPS_POS, id:sub(4))
        if st then
            local cur = tonumber(st.get()) or 0
            local nv = cur + ((id:sub(1, 2) == "ic") and st.step or -st.step)
            if st.min and nv < st.min then nv = st.min end
            st.set(nv)
            EPS_Set("tx_" .. st.id, {text = EPS_StepText(st)})
        end
    elseif id:sub(1, 3) == "in_" then
        local st = EPS_Find(EPS_STEPS, id:sub(4)) or EPS_Find(EPS_STEPS_POS, id:sub(4))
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
                    if st.min and n < st.min then
                        n = st.min
                        EPS_Set("in_" .. st.id, {value = tostring(n)})
                    end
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
if not EPS_HAS_UI then Log("`9UI menu not available, starting ROTASI automatically.") end
Log("`8Please Wait A Moment...")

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
            Log("`4Please enter a world before running this script!")
            TextOverlay("`4Please enter a world before running this script!")
            EPS_Set("eps_status", {text = "Status: Enter a world first"})
            EPS_LAST_STATUS = ""
        else
            EPS_RUNNING = true
            ScriptRunning = true
            EPS_LAST_STATUS = ""
            pcall(EPS_Refresh)
            local okR, errR = pcall(RunRotasi)
            ScriptRunning = false
            EPS_RUNNING = false
            if not okR then Log("`4ROTASI error: " .. tostring(errR)) end
            EPS_AddMenuHook()
            EPS_LAST_STATUS = ""
            pcall(EPS_Refresh)
        end
    end
    Sleep(100)
end

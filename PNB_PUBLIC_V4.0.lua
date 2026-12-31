BackgroundID = 12840
TakeMagFromBehind = false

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

AutoBuyTakeConsumables = false
WorldConsume = "FREEBUFF"
VendingBackgroundID = 298

AutoDonate = false
DonateX = 0
DonateY = 0

AutoBuyCheats = true
DelayBuyCheat = 30

WebhookPNB = true
WebhookReconnect = true
WebhookUrl = ""
DelayWebhook = 5

NoGemsDrop = true
SuckBgems = false
IgnoreOther = false

if type(SetFPSLimit) == "function" then pcall(SetFPSLimit, 30) end

if pnbX == 0 and pnbY == 0 then
    pnbX = math.floor(GetLocal().pos.x / 32)
    pnbY = math.floor(GetLocal().pos.y / 32)
end
if TelX == 0 and TelY == 0 then
    TelX = math.floor(GetLocal().pos.x / 32)
    TelY = math.floor(GetLocal().pos.y / 32)
end
if DonateX == 0 and DonateY == 0 then
    DonateX = math.floor(GetLocal().pos.x / 32)
    DonateY = math.floor(GetLocal().pos.y / 32)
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
    local now = os and os.time() or 0
    if now - (lastLogTimes[channel] or -999999) >= seconds then
        lastLogTimes[channel] = now
        Log(msg)
    end
end

local function SafeItemId(name)
    if type(GetItemInfo) ~= "function" then return nil end
    local ok, info = pcall(GetItemInfo, name)
    if ok and info and info.id then return info.id end
    return nil
end

PGemsID = SafeItemId("Pink Gemstone")
BGemsID = SafeItemId("Infinity Gems")

Log("`8Please Wait A Moment...")

function InWorld()
    local ok, tile = pcall(GetTile, 0, 0)
    if not (ok and tile ~= nil) then return false end
    local okw, w = pcall(GetWorld)
    return okw and w ~= nil
end

function InNamedWorld(name)
    if not InWorld() then return false end
    local ok, w = pcall(GetWorld)
    if not ok or not w then return false end
    local cur = tostring(w.name or ""):upper()
    return cur ~= "" and cur == tostring(name or WorldName or ""):upper()
end

function JoinPNBWorld(maxAttempts, needName)
    maxAttempts = maxAttempts or 10
    local function arrived()
        if needName then return InNamedWorld(WorldName) end
        return InWorld()
    end
    local attempts = 0
    while not arrived() and attempts < maxAttempts do
        attempts = attempts + 1
        Log(("Back To `0%s (attempt #%d)"):format(tostring(WorldName), attempts))
        pcall(SendPacket, 3, "action|join_request\nname|" .. tostring(WorldName) .. "\n|\ninvitedWorld|0")
        local left = 15000
        while left > 0 and not arrived() do
            Sleep(500)
            left = left - 500
        end
    end
    return arrived()
end

function inv(id)
    local ok, list = pcall(GetInventory)
    if not ok or type(list) ~= "table" then return 0 end
    for _, item in pairs(list) do
        if item.id == id then
            return item.amount
        end
    end
    return 0
end

function obj(id)
    if not id or id == 0 then return 0 end
    local total = 0

    if type(Client) == "table" and type(Client.GetObjects) == "function" then
        local ok, list = pcall(Client.GetObjects)
        if ok and type(list) == "table" then
            for _, o in pairs(list) do
                if o.id == id then
                    total = total + (tonumber(o.amount) or 1)
                end
            end
            return total
        end
    end

    if type(GetObjectList) == "function" then
        local ok, list = pcall(GetObjectList)
        if ok and type(list) == "table" then
            for _, o in pairs(list) do
                if o.id == id then
                    total = total + (tonumber(o.amount) or 1)
                end
            end
        end
    end

    return total
end

local world = GetWorld()
local MAX_X = (world and world.width) and (world.width - 1) or 199
local MAX_Y = (world and world.height) and (world.height - 1) or 199

function TileExists(x, y)
    if x < 0 or x > MAX_X or y < 0 or y > MAX_Y then
        return false
    end
    local ok, tile = pcall(GetTile, x, y)
    return ok and tile ~= nil
end

function GetMagTile()
    if TileExists(209, 0) then
        Mag = GetMag(209, 209)
    elseif TileExists(199, 0) then
        Mag = GetMag(199, 199)
    elseif TileExists(149, 0) then
        Mag = GetMag(149, 149)
    elseif TileExists(99, 0) then
        Mag = GetMag(99, 59)
    elseif TileExists(29, 0) then
        Mag = GetMag(29, 29)
    else
        Mag = GetMag(MAX_X, MAX_Y)
    end
end

function GetMag(a, b)
    local tile = {}
    local endX = math.min(a, MAX_X)
    local endY = math.min(b, MAX_Y)

    if TakeMagFromBehind then
        for y = endY, 0, -1 do
            for x = endX, 0, -1 do
                if TileExists(x, y) then
                    local t = GetTile(x, y)
                    if t.fg == 5638 and t.bg == BackgroundID then
                        table.insert(tile, {x = x, y = y})
                    end
                end
            end
        end
    else
        for y = 0, endY do
            for x = 0, endX do
                if TileExists(x, y) then
                    local t = GetTile(x, y)
                    if t.fg == 5638 and t.bg == BackgroundID then
                        table.insert(tile, {x = x, y = y})
                    end
                end
            end
        end
    end
    return tile
end

function CountMagsByBg(bg)
    local count = 0
    for y = 0, MAX_Y do
        for x = 0, MAX_X do
            local ok, t = pcall(GetTile, x, y)
            if ok and t and t.fg == 5638 and t.bg == bg then
                count = count + 1
            end
        end
    end
    return count
end

function SetPos(x, y)
    local ok, me = pcall(GetLocal)
    if not ok or not me or not me.netid then return end
    pcall(SendVariantList, {
        [0] = "OnSetPos",
        [1] = {x = x * 32, y = y * 32}
    }, me.netid)
end

function FindTP(x, y)
    if not InWorld() then return end
    local ok, me = pcall(GetLocal)
    if not ok or not me or not me.pos then return end
    local pos = me.pos
    local iX = math.floor(pos.x / 32)
    local iY = math.floor(pos.y / 32)

    while iY ~= y do
        if not InWorld() then return end
        iY = iY + (y > iY and 1 or -1)
        SetPos(iX, iY)
        Sleep(100)
    end

    while iX ~= x do
        if not InWorld() then return end
        iX = iX + (x > iX and 1 or -1)
        SetPos(iX, iY)
        Sleep(100)
    end
end

function FindTPVertical(x, y)
    SendPacketRaw(false, {
        state = 32, x = x * 32 - 1, y = y * 32 - 1, px = -1, py = -1
    })
end

function FindTPLeft(x, y)
    SendPacketRaw(false, {
        state = 48, x = x * 32, y = y * 32, px = x, py = y
    })
end

function FindTPRight(x, y)
    SendPacketRaw(false, {
        state = 16, x = x * 32, y = y * 32, px = x, py = y
    })
end

function CheatTurnOff()
    SendPacket(2, [[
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
    SendPacket(2, [[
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

function wrenchMe()
    local ok, me = pcall(GetLocal)
    if not ok or not me then return end
    pcall(SendPacket, 2, "action|wrench\n|netid|" .. tostring(me.netid))
end

function Wrench(x, y)
    SendPacketRaw(false, {
        type = 3, state = 32, value = 32, px = x, py = y, x = x * 32, y = y * 32
    })
end

function AutoConvert()
    Sleep(500)
    MaxGems = MaxGems or 400000
    local Gems = 0
    local okG, gi = pcall(GetPlayerInfo)
    if okG and gi and gi.gems then
        Gems = gi.gems
    else
        local okG2, gi2 = pcall(GetPlayerItems)
        if okG2 and gi2 and gi2.gems then Gems = gi2.gems end
    end

    if SuckBgems then
        if not BGemsID then BGemsID = SafeItemId("Infinity Gems") end
        if BGemsID then
            local okB, countB = pcall(obj, BGemsID)
            if okB then BGems = countB end
        else
            LogEvery("bgemsid", 60, "`4BGems item not found, Suck BGems skipped.")
        end
        if BGemsID and BGems >= 1000 then
            LogEvery("suck", 30, "Sucking Black Gems (" .. tostring(BGems) .. " on the floor)...")
            SendPacket(2, [[
action|dialog_return
dialog_name|popup
buttonClicked|bgem_suckall
]])
            Sleep(1000)
        end
    end

    if AutoDonate then
        if inv(7188) > 2 then
            LogEvery("donate", 30, "Donating 2 BGL at X: " .. tostring(DonateX) .. ", Y: " .. tostring(DonateY))
            Wrench(DonateX, DonateY)
            Sleep(400)
            SendPacket(2, "action|dialog_return\ndialog_name|donate_item\nx|" .. DonateX .. "|\ny|" .. DonateY .. "|\nitem|7188|\ndoncount|2\n")
            Sleep(1000)
        end
    end

    if AutoBuyWL then
        if inv(242) < 100 and inv(1796) < 100 and inv(7188) < 100 and Gems >= MaxGems then
            LogEvery("convert", 30, "Gems reached the limit, buying World Lock pack...")
            SendPacket(2, "action|buy\nitem|buy_worldlockpack")
            Sleep(1000)
        elseif inv(242) >= 100 and inv(1796) < 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Converting 100 World Lock into Diamond Lock...")
            SendPacketRaw(false, {type = 10, value = 242})
            Sleep(1000)
        elseif inv(1796) >= 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Converting 100 Diamond Lock into BGL at the telephone...")
            SendPacket(2, [[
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
            SendPacket(2, [[
action|dialog_return
dialog_name|info_box
buttonClicked|make_bgl]])
            Sleep(1000)
        end
    end

    if ConvertDLBGL then
        if Gems >= MaxGems and inv(1796) < 100 and inv(7188) < 100 then
            LogEvery("convert", 30, "Gems reached the limit, converting gems to Diamond Lock at the telephone...")
            SendPacket(2, [[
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
            SendPacket(2, [[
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
            SendPacket(2, [[
action|dialog_return
dialog_name|info_box
buttonClicked|make_bgl]])
            Sleep(1000)
        end
    end

    if ConvertBGL then
        if Gems > MaxGems and inv(7188) < 100 then
            LogEvery("convert", 30, "Gems reached the limit, converting gems to BGL at the telephone...")
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|53785|\nx|" .. TelX .. "|\ny|" .. TelY .. "|\nbuttonClicked|bglconvert2")
            Sleep(1000)
        elseif inv(7188) >= 100 then
            LogEvery("convert", 30, "Combining 100 BGL (make_bgl)...")
            SendPacket(2, [[
action|dialog_return
dialog_name|info_box
buttonClicked|make_bgl]])
            Sleep(1000)
        end
    end
end

function EnableGhost()
    if Ghost then
        Ghost = false
        Log("Toggling ghost mode (/ghost)")
        Sleep(500)
        SendPacket(2, [[
action|input
|text|/ghost]])
        if IgnoreOther then
          Log("Re-entering the world to apply Ignore Other...")
          SendPacket(3, [[
action|join_request
name|]] .. WorldName .. [[
|
invitedWorld|0]])
          Sleep(2000)
        end
    end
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

local function SafeTime()
    if type(os) ~= "table" or type(os.time) ~= "function" then return 0 end
    local ok, t = pcall(os.time)
    return (ok and tonumber(t)) or 0
end

local function SafeNick()
    if type(GetLocal) ~= "function" then return "Unknown" end
    local ok, l = pcall(GetLocal)
    if not ok or not l or not l.name then return "Unknown" end
    local n = tostring(l.name):gsub("`%S", "")
    return n:match("%S+") or "Unknown"
end

local function SafeWorldName()
    if type(GetWorld) ~= "function" then return "Unknown" end
    local ok, w = pcall(GetWorld)
    if ok and w and w.name then return tostring(w.name) end
    return "Unknown"
end

local function WebhookPostLegacy(url, data)
    local ok, err = pcall(MakeRequest, url, "POST",
        {["Content-Type"] = "application/json"}, data)
    if ok then return true end
    local ok2, err2 = pcall(MakeRequest, url, "POST",
        {["Content-Type"] = "application/json"}, data, 8000)
    if ok2 then return true end
    return false, err or err2
end

local function WebhookPostNew(url, data)
    local ok, err = pcall(MakeRequest, url,
        {["Content-Type"] = "application/json"}, data,
        {method = "POST", timeout = 8, follow = true})
    if not ok then return false, err end
    return true
end

function SendWebhook(url, data)
    if not url or url == "" or not data then return false end
    if type(MakeRequest) == "function" then
        local last_err = nil
        local posts = {WebhookPostLegacy, WebhookPostNew}
        if WebhookAPIVersion == "new" then posts = {WebhookPostNew, WebhookPostLegacy} end
        for _, fn in ipairs(posts) do
            local ok, err = fn(url, data)
            if ok then
                Log("Webhook sent.")
                return true
            end
            last_err = err
        end
        Log("`4Webhook MakeRequest failed: " .. tostring(last_err))
    end
    if type(Http) == "table" and type(Http.Post) == "function" then
        local ok = pcall(Http.Post, url, data,
            {["Content-Type"] = "application/json"})
        if ok then Log("Webhook sent (Http.Post).") return true end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok = pcall(syn.request, {
            Url = url, Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = data
        })
        if ok then Log("Webhook sent (syn.request).") return true end
    end
    Log("`4Webhook failed: no HTTP function available.")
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
    sec = tonumber(sec) or 0
    if sec < 0 then sec = 0 end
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

function SendInfoPNB()
    pcall(function()
        if not WebhookPNB then return end

        if not BGemsID then BGemsID = SafeItemId("Infinity Gems") end
        if not PGemsID then PGemsID = SafeItemId("Pink Gemstone") end

        local PGems = (PGemsID and (pcall(obj) and obj(PGemsID))) or 0
        local BGems = (BGemsID and (pcall(obj) and obj(BGemsID))) or 0

        local Gems = 0
        local ok, gi = pcall(GetPlayerInfo)
        if ok and gi and gi.gems then
            Gems = gi.gems
        else
            local ok2, g2 = pcall(GetPlayerItems)
            if ok2 and g2 and g2.gems then Gems = g2.gems end
        end

        local uptime = 0
        local now = SafeTime()
        if now > 0 and (StartTime or 0) > 0 then
            uptime = now - StartTime
            if uptime < 0 then uptime = 0 end
        end

        local days = math.floor(uptime / 86400)
        local hours = math.floor(uptime % 86400 / 3600)
        local minutes = math.floor(uptime % 3600 / 60)
        local seconds = math.floor(uptime % 60)
        local uptimeText = string.format("%dd %dh %dm %ds", days, hours, minutes, seconds)
        local fields = {
            {name = "<:player:1583294675995988128> Account", value = Nick or SafeNick(), inline = false},
            {name = "<:signal:1583294612527906978> World", value = WorldName or SafeWorldName(), inline = false},
            {name = "Phase", value = "PNB", inline = false},
            {name = "<:magplant:1583295462692360363> MAGPLANT PNB", value = string.format("%d/%d", Now or 0, #Mag), inline = false},
            {name = "PTHT", value = "-", inline = false},
            {name = "CONSUMABLE", value = string.format("<:arroz:1550006242989056010> %d\n<:songpyeon:1550006270856138832> %d\n<:eggbenedict:1550006197757677599> %d", inv(4604), inv(1056), inv(1474)), inline = false},
            {name = "GEMS SECTION", value = "<:GemSprites:1550006138559275038> " .. FDot(Gems), inline = false},
            {name = "Total LOCK", value = string.format("<:bgl:1550131186024849539> %d  <:dl:1550130284291428402> %d", inv(7188), inv(1796)), inline = false},
            {name = "<:clockss:1583295363975225344> UPTIME", value = uptimeText, inline = false}
        }

        local payload = BuildBaseEmbed(
            "PNB STATUS",
            3066993,
            fields,
            "Script Made By epshax (Creative Growtopia)"
        )
        SendWebhook(WebhookUrl, payload)
        Log("Sending PNB status webhook...")
    end)
end

function AllEmptyWebhook()
    pcall(function()
        if not WebhookPNB then return end
        local fields = {
            {name = "Status: All Magplants Are Empty!",
             value = "**" .. (Nick or SafeNick()) .. "** Now Is Still Searching Magplant...",
             inline = false}
        }
        SendWebhook(WebhookUrl, BuildBaseEmbed(
            "PNB LOG",
            15158332,
            fields,
            "Creative Growtopia"
        ))
    end)
end

function ReconnectedWebhook()
    pcall(function()
        if not (WebhookPNB and WebhookReconnect) then return end
        local fields = {
            {name = "Status: Success Reconnect!",
             value = "**" .. (Nick or SafeNick()) .. "** Now Is In **" .. (WorldName or SafeWorldName()) .. "**",
             inline = false}
        }
        SendWebhook(WebhookUrl, BuildBaseEmbed(
            "✅ PNB LOG",
            3066993,
            fields,
            "Creative Growtopia"
        ))
    end)
end

function ReconnectingWebhook()
    pcall(function()
        if not (WebhookPNB and WebhookReconnect) then return end
        local fields = {
            {name = "Status: Reconnecting...",
             value = "**" .. (Nick or SafeNick()) .. "** Is Disconnected!",
             inline = false}
        }
        SendWebhook(WebhookUrl, BuildBaseEmbed(
            "⚠️ PNB LOG",
            15158332,
            fields,
            "Creative Growtopia"
        ))
    end)
end

function CheckTime()
    if not WebhookPNB then return end
    local now = SafeTime()
    if now == 0 then return end
    local ok, gw = pcall(GetWorld)
    if not ok or gw == nil then return end
    if not GetRemote then return end
    local delayMin = (tonumber(DelayWebhook) or 5) * 60
    if (now - (LastTime or 0)) >= delayMin then
        SendInfoPNB()
        Sleep(1000)
        LastTime = now
    end
end

function AutoPNB()
    if not Mag or #Mag == 0 then return false end
    if not Now or Now < 1 then Now = 1 end
    if Now > #Mag then Now = 1 end
    if Ghost then return EnableGhost() end

    if BlockSB and InWorld() then
        BlockSB = false
        Sleep(500)
        Log("Disabling radio (/radio)")
        SendPacket(2, [[
action|input
|text|/radio]])
    end

    if inv(cid or 0) < 1 and AutoBuyTakeConsumables and InWorld() and GetRemote then
        Sleep(500)
        TakeConsumes()
    end

    if not InWorld() then
        Log("`4Disconnected! Reconnecting...")
        if WebhookPNB and WebhookReconnect then ReconnectingWebhook() end
        Sleep(2300)
        if not JoinPNBWorld(10) then return false end
        Log("`2Successfully Join World")
        if WebhookPNB and WebhookReconnect then ReconnectedWebhook() end
        wrenchMe()
        Sleep(1400)
        if Ghost then return EnableGhost() end
        MagW = false
        GetRemote = false
    end

    local gw = GetWorld()
    if gw == nil then
        Sleep(500)
        return false
    end
    if gw.name ~= WorldName then
        Log("`4Invalid World. Going back to " .. tostring(WorldName))
        if WebhookPNB and WebhookReconnect then ReconnectingWebhook() end
        Sleep(2300)
        if not JoinPNBWorld(10, true) then return false end
        Log("`2Successfully Join World")
        if WebhookPNB and WebhookReconnect then ReconnectedWebhook() end
        wrenchMe()
        Sleep(1400)
        if Ghost then return EnableGhost() end
        MagW = false
        GetRemote = false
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
        SendPacket(2, [[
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
    end

    if GetRemote then
        if pnbX and pnbY then
            if not Taking then
                local loc = GetLocal()
                if loc and loc.pos then
                    local lx = math.floor(loc.pos.x / 32)
                    local ly = math.floor(loc.pos.y / 32)
                    if lx ~= pnbX or ly ~= pnbY then
                        LogEvery("walk", 10, "Moving to PnB position X: " .. math.floor(pnbX) .. ", Y: " .. math.floor(pnbY))
                        CheatTurnOff(); Sleep(650); wrenchMe()
                        FindTP(pnbX, pnbY)
                        PendingCheatOn = true
                        CheatOn = false
                    else
                        if PendingCheatOn then
                            local loc2 = GetLocal()
                            if loc2 and pnbX and pnbY then
                                local lx2 = loc2.pos.x // 32
                                local ly2 = loc2.pos.y // 32
                                if lx2 == pnbX and ly2 == pnbY then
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
            CheckTime()
            return true
        elseif not InWorld() then
            return
        end
    else
        local m = Mag[Now]
        if m and m.x and m.y then
            if CheatStopped then
                Sleep(500)
                LogOnce("takeremote", ("Taking remote from Magplant #%d/%d at X: %d, Y: %d"):format(Now, #Mag, m.x, m.y))
                FindTP(m.x, m.y - 1)
                Wrench(Mag[Now].x, Mag[Now].y)
                Sleep(500)
                return true
            else
                Sleep(500)
            end
        elseif not m then
            Now = (Now == #Mag) and 1 or (Now + 1)
            Log("AutoPNB: Current mag missing, advancing to next.")
            local nextm = Mag[Now]
            if nextm and nextm.x and nextm.y then
                FindTP(nextm.x, nextm.y - 1)
                return true
            end
        elseif not InWorld() then
            return
        end
    end
    return false
end

function AutoConsume(id)
    SendPacketRaw(false, {
        type = 3, value = id, px = pnbX, py = pnbY, x = pnbX * 32, y = pnbY * 32
    })
    Sleep(500)
end

local function onvariantPNB(var)
  local ev = var[0]
  local v1 = var[1]
  local v2 = var[2]

  if ev == "OnSDBroadcast" then
    Log("Super Broadcast detected, toggling /radio")
    SendPacket(2, [[
action|input
|text|/radio]])
  elseif type(v1) == "string" and v1:find("backpack slots.") then
    if v1:find("Ghost in the shell") then Ghost = false else Ghost = true end
    if v1:find("Breaking Gems") then arroz = false else arroz = true end
    if v1:find("Lucky!") then clover = false else clover = true end
    if v1:find("Cheater") then cheat = false else cheat = true end
    LogEvery("status", 20, ("Buff status: Ghost=%s, Arroz=%s, Lucky=%s, Cheater=%s"):format(
      Ghost and "ON" or "OFF", arroz and "OFF" or "ON", clover and "OFF" or "ON", cheat and "OFF" or "ON"))
    return false
  elseif ev == "OnConsoleMessage" then
    if type(v1) == "string" and v1:find("Radio enabled,") then BlockSB = true end
    if type(v1) == "string" and v1:find("World Locked") and not TakeConsume then
      if v1:find(tostring(WorldName)) then
        Log("World locked message received for this world.")
        MagW = false; GetRemote = false
      else
        Log("World locked message received for another world, going back to " .. tostring(WorldName))
        MagW = false; GetRemote = false; Ghost = true
        SendPacket(3, [[
action|join_request
name|]] .. tostring(WorldName) .. [[
|
invitedWorld|0]])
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
    if v2 and v2:find("You received a MAGPLANT 5000 Remote") then
      Log(("Remote received from Magplant #%d"):format(Now))
      ResetLogOnce("takeremote")
      GetRemote = true; PendingCheatOn = true; Taking = false
    elseif v2 and v2:find("The MAGPLANT 5000 is empty") and not CheatOff and not AutoRemote then
      Log(("Magplant #%d is empty, switching to the next one."):format(Now))
      GetRemote = false; CheatOff = true; MagW = false; CheatStopped = false; Taking = true
    end
  elseif ev == "OnDialogRequest" and not GetRemote then
    if not Mag or #Mag == 0 then return false end
    local cur = Mag[Now]
    if not cur then return false end
    if v1 and v1:find("ACTIVE") and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
      if v1:find("Seed") then
        Log(("Magplant #%d contains seeds, skipping."):format(Now))
        Now = (Now == #Mag) and 1 or (Now + 1)
      else
        SendPacket(2, [[
action|dialog_return
dialog_name|magplant_edit
x|]] .. cur.x .. [[
|
y|]] .. cur.y .. [[
|
buttonClicked|getRemote
]])
      end
    elseif v1 and v1:find("DISABLED") and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
      Log(("Magplant #%d is disabled, skipping."):format(Now))
      if WebhookPNB and Now == #Mag then AllEmptyWebhook() end
      Now = (Now == #Mag) and 1 or (Now + 1)
    elseif v1 and v1:find("The machine is disabled.") and v1:find(cur.x .. "\n") and v1:find(cur.y .. "\n") then
      Log(("Magplant #%d is disabled, skipping."):format(Now))
      if WebhookPNB and Now == #Mag then AllEmptyWebhook() end
      Now = (Now == #Mag) and 1 or (Now + 1)
    end
  end
  return false
end

AddHook("OnVariant", "autopnb", function(var)
    local ok, err = pcall(onvariantPNB, var)
    if not ok then Log("`4OnVariant error: " .. tostring(err)) end
    return false
end)

VendingTiles = {}
VendingTilesValid = false

function ScanVendingTiles()
    local w = GetWorld()
    if not w then return end
    local maxX = math.min(w.width - 1, MAX_X)
    local maxY = math.min(w.height - 1, MAX_Y)
    local tiles = {}

    if TakeMagFromBehind then
        for y = maxY, 0, -1 do
            for x = maxX, 0, -1 do
                if TileExists(x, y) then
                    local t = GetTile(x, y)
                    if t.fg == 9268 and t.bg == VendingBackgroundID then
                        table.insert(tiles, {x = x, y = y})
                    end
                end
            end
        end
    else
        for y = 0, maxY do
            for x = 0, maxX do
                if TileExists(x, y) then
                    local t = GetTile(x, y)
                    if t.fg == 9268 and t.bg == VendingBackgroundID then
                        table.insert(tiles, {x = x, y = y})
                    end
                end
            end
        end
    end

    VendingTiles = tiles
    VendingTilesValid = true
    Log("Scanned " .. #tiles .. " vending tiles with background " .. VendingBackgroundID)
end

function TakeConsumes()
    local needToBuy = false
    if (ConsumeArroz and inv(4604) < 1) or
       (ConsumeClover and inv(528) < 1) or
       (ConsumeSongpyeon and inv(1056) < 1) then
        needToBuy = true
    end
    if not AutoBuyTakeConsumables or not needToBuy then return end
    Taking = true; TakeConsume = true; GetRemote = false
    CheatOn = false; CheatOff = false; MagW = false
    local gw = GetWorld()
    if gw and gw.name ~= WorldConsume then
        Log("Moving to consume world: " .. WorldConsume)
        SendPacket(3, string.format([[
action|join_request
name|%s
|
invitedWorld|0]], WorldConsume))
        Sleep(7000)
    end
    ScanVendingTiles()
    if #VendingTiles == 0 then
        Log("No vending tiles found with background " .. VendingBackgroundID .. " in " .. WorldConsume)
    else
        Log("Found " .. #VendingTiles .. " vending tiles. Visiting each...")
        for _, tile in ipairs(VendingTiles) do
            FindTP(tile.x, tile.y); Sleep(500)
            Wrench(tile.x, tile.y); Sleep(200)
            SendPacket(2, string.format([[
action|dialog_return
dialog_name|vend_buyconfirm
x|%d
y|%d
buyamount|200
]], tile.x, tile.y))
            Sleep(800)
            SendPacket(2, string.format([[
action|dialog_return
dialog_name|vend_edit
x|%d
y|%d
buttonClicked|pullstock
]], tile.x, tile.y))
            Sleep(800)
            Log("Take completed at (" .. tile.x .. "," .. tile.y .. ")")
        end
    end
    gw = GetWorld()
    if gw and gw.name ~= WorldName then
        Log("Returning to main world: " .. WorldName)
        SendPacket(3, string.format([[
action|join_request
name|%s
|
invitedWorld|0]], WorldName))
        Sleep(15000)
    end
    Taking = false; TakeConsume = false
    Sleep(1200)
    wrenchMe()
end

function StartPNB()
    WorldName = GetWorld().name or "Unknown"
    GetMagTile()
    if 0 == #Mag then
        Log("`7Please Set Magplant Background")
    else
        Log("PnB On Progress...")
        Sleep(200)
        Nick = SafeNick()
        StartTime = SafeTime()
        LastTime = SafeTime()
        MaxGems = MaxGems or 0
        NoGemsDrop = NoGemsDrop
        CheckIgnore = IgnoreOther and 1 or 0

        BGemsID = SafeItemId("Infinity Gems") or BGemsID
        PGemsID = SafeItemId("Pink Gemstone") or PGemsID
        Log("BGems item: Infinity Gems (ID " .. tostring(BGemsID) .. ")")
        Log("PGems item: Pink Gemstone (ID " .. tostring(PGemsID) .. ")")

        if MOD then end
        CheckBuff = AutoBuff and 1 or 0
        CheckRemote = AutoRemote and 1 or 0
        CheckGems = NoGemsDrop and 1 or 0
        Now = 1
        GetRemote = false; CheatOff = false; CheatOn = false
        CheatStopped = true; Ghost = false; MagW = false
        ghost = true; exitSent = false
        Sleep(1000)
        if AutoBuyCheats then
            Log("Buying cheats...")
            SendPacket(2, [[
action|dialog_return
dialog_name|buycheat
dialog_name|cheats
buttonClicked|1
]])
            Sleep(1000)
        end
        Log("Disabling radio (/radio)")
        SendPacket(2, [[
action|input
|text|/radio]])
        Sleep(1000)
        CheatTurnOff()
        Log("Starting PNB | World: " .. tostring(WorldName) .. " | Account: " .. tostring(Nick) .. " | Magplants: " .. #Mag)
        Log("Position X: " .. math.floor(pnbX) .. ", Y: " .. math.floor(pnbY) .. " | Vertical: " .. tostring(VerticalPNB) .. " | Mirror: " .. tostring(MirrorPNB))
        Sleep(1000)
        repeat
            Sleep(500)
            local ok, err = pcall(AutoPNB)
            if not ok then
                Log("`4AutoPNB error: " .. tostring(err))
                Sleep(1000)
            end
        until not ScriptRunning
    end
end

ScriptRunning = false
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

EPS_TOGGLES = {
    {id = "AutoBuff", label = "Auto Buff", get = function() return AutoBuff end, set = function(v) AutoBuff = v end},
    {id = "AutoRemote", label = "Auto Magplant Remote", get = function() return AutoRemote end, set = function(v) AutoRemote = v end},
    {id = "AutoBuyCheats", label = "Auto Buy Cheats", get = function() return AutoBuyCheats end, set = function(v) AutoBuyCheats = v end},
    {id = "NoGemsDrop", label = "No Gems Drop", get = function() return NoGemsDrop end, set = function(v) NoGemsDrop = v end},
    {id = "IgnoreOther", label = "Ignore Other", get = function() return IgnoreOther end, set = function(v) IgnoreOther = v end},
    {id = "SuckBgems", label = "Suck Black Gems", get = function() return SuckBgems end, set = function(v) SuckBgems = v end},
    {id = "TakeMagFromBehind", label = "Take Mag From Behind", get = function() return TakeMagFromBehind end, set = function(v) TakeMagFromBehind = v end},
    {id = "VerticalPNB", label = "Vertical PNB", get = function() return VerticalPNB end, set = function(v) VerticalPNB = v end},
    {id = "MirrorPNB", label = "Mirror PNB", get = function() return MirrorPNB end, set = function(v) MirrorPNB = v end},
    {id = "ConvertBGL", label = "Convert Gems To BGL", get = function() return ConvertBGL end, set = function(v) ConvertBGL = v end},
    {id = "ConvertDLBGL", label = "Convert Gems To DL", get = function() return ConvertDLBGL end, set = function(v) ConvertDLBGL = v end},
    {id = "AutoBuyWL", label = "Auto Buy World Lock", get = function() return AutoBuyWL end, set = function(v) AutoBuyWL = v end},
    {id = "AutoDonate", label = "Auto Donate", get = function() return AutoDonate end, set = function(v) AutoDonate = v end},
}

EPS_TOGGLES_EXTRA = {
    {id = "ConsumeArroz", label = "Auto Consume Arroz", get = function() return ConsumeArroz end, set = function(v) ConsumeArroz = v end},
    {id = "ConsumeClover", label = "Auto Consume Clover", get = function() return ConsumeClover end, set = function(v) ConsumeClover = v end},
    {id = "ConsumeSongpyeon", label = "Auto Consume Songpyeon", get = function() return ConsumeSongpyeon end, set = function(v) ConsumeSongpyeon = v end},
    {id = "AutoBuyTakeConsumables", label = "Auto Buy Consumables", get = function() return AutoBuyTakeConsumables end, set = function(v) AutoBuyTakeConsumables = v end},
}

EPS_STEPS = {
    {id = "MaxGems", label = "Max Gems", step = 500000, min = 0, get = function() return MaxGems end, set = function(v) MaxGems = v end},
    {id = "DelayBuyCheat", label = "Delay Buy Cheat (s)", step = 5, min = 0, get = function() return DelayBuyCheat end, set = function(v) DelayBuyCheat = v end},
    {id = "BackgroundID", label = "Magplant BG ID", input = true, min = 0, get = function() return BackgroundID end, set = function(v) BackgroundID = v end},
    {id = "WorldConsume", label = "Consumable World", text = true, get = function() return WorldConsume end, set = function(v) WorldConsume = v end},
    {id = "VendingBackgroundID", label = "Vending BG ID", input = true, min = 0, get = function() return VendingBackgroundID end, set = function(v) VendingBackgroundID = v end},
    {id = "WebhookUrl", label = "Webhook URL", text = true, get = function() return WebhookUrl end, set = function(v) WebhookUrl = v end},
}

EPS_POS = {
    {id = "pnb", label = "PNB", get = function() return tostring(pnbX) .. ", " .. tostring(pnbY) end},
    {id = "phone", label = "Telephone", get = function() return tostring(TelX) .. ", " .. tostring(TelY) end},
    {id = "donate", label = "Donate", get = function() return tostring(DonateX) .. ", " .. tostring(DonateY) end},
}

function EPS_BuildMenu()
    if not EPS_HAS_UI then return end
    UI.Window("eps_menu", {title = "EPSHAX PNB MENU", width = 420, height = 610})
    if UI.BeginTabBar("eps_tabs", {parent = "eps_menu"}) then
        if UI.BeginTabItem("eps_tab_main", {text = "Main"}) then
            for _, t in ipairs(EPS_TOGGLES) do epsToggle(t) end
            UI.EndTabItem()
        end
        if UI.BeginTabItem("eps_tab_extra", {text = "Extra"}) then
            for _, t in ipairs(EPS_TOGGLES_EXTRA) do epsToggle(t) end
            UI.Separator("eps_sep_extra", {})
            for _, st in ipairs(EPS_STEPS) do epsStep(st) end
            UI.Separator("eps_sep_pos", {})
            for _, p in ipairs(EPS_POS) do epsPos(p) end
            UI.EndTabItem()
        end
        UI.EndTabBar()
    end
    UI.Separator("eps_sep1", {parent = "eps_menu"})
    UI.Button("btn_start", {parent = "eps_menu", text = "START PNB", width = 150})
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
    if a == "pnb" then
        local x, y = EPS_Here()
        if x then
            pnbX = x
            pnbY = y
        end
        EPS_Set("tx_pos_pnb", {text = EPS_PosText(EPS_POS[1])})
    elseif a == "phone" then
        local x, y = EPS_Here()
        if x then
            TelX = x
            TelY = y
        end
        EPS_Set("tx_pos_phone", {text = EPS_PosText(EPS_POS[2])})
    elseif a == "donate" then
        local x, y = EPS_Here()
        if x then
            DonateX = x
            DonateY = y
        end
        EPS_Set("tx_pos_donate", {text = EPS_PosText(EPS_POS[3])})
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
        local mags = (type(Mag) == "table") and #Mag or 0
        local now = tonumber(Now) or 0
        text = "Running | Magplant: " .. tostring(now) .. "/" .. tostring(mags) .. " | Gems: " .. tostring(FDot(GetGems()))
        prog = (mags > 0) and math.max(0, math.min(1, now / mags)) or 0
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
    elseif id:sub(1, 3) == "cb_" then
        local t = EPS_Find(EPS_TOGGLES, id:sub(4)) or EPS_Find(EPS_TOGGLES_EXTRA, id:sub(4))
        if t then
            local b = epsCheckValue(id, value)
            if b ~= nil then
                t.set(b)
                if t.id == "IgnoreOther" then CheckIgnore = IgnoreOther and 1 or 0 end
                if t.id == "AutoBuff" then CheckBuff = AutoBuff and 1 or 0 end
                if t.id == "AutoRemote" then CheckRemote = AutoRemote and 1 or 0 end
                if t.id == "NoGemsDrop" then CheckGems = NoGemsDrop and 1 or 0 end
            end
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
if not EPS_HAS_UI then Log("`9UI menu not available, starting PNB automatically.") end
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
            Log("`4Please Enter A World Before Running This Script!")
            TextOverlay("`4Please Enter A World Before Running This Script!")
            EPS_Set("eps_status", {text = "Status: Enter a world first"})
            EPS_LAST_STATUS = ""
        else
            EPS_RUNNING = true
            ScriptRunning = true
            EPS_LAST_STATUS = ""
            pcall(EPS_Refresh)
            local okR, errR = pcall(StartPNB)
            ScriptRunning = false
            EPS_RUNNING = false
            if not okR then Log("`4PNB error: " .. tostring(errR)) end
            EPS_AddMenuHook()
            EPS_LAST_STATUS = ""
            pcall(EPS_Refresh)
        end
    end
    Sleep(100)
end

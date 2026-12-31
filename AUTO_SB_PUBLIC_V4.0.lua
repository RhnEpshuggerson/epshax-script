WebhookEnabled = true
WebhookUrl = ""
WebhookReconnect = true
WebhookFooter = "Creative Growtopia"

SBMessages = {
    "Hello everyone! Visit my world!",
}
CustomTag = ""
TotalSB = 0
DelaySB = 60000
StartDelay = 3000
MinGems = 0
MaxMessageLength = 119
AutoRejoin = true
RejoinInterval = 15000

if type(SetFPSLimit) == "function" then pcall(SetFPSLimit, 30) end

function TextOverlay(text)
    pcall(SendVariantList, {[0] = "OnTextOverlay", [1] = tostring(text)})
end

function Log(x)
    pcall(LogToConsole, "`9[EPSHAX]`1 " .. tostring(x))
end

function SafeTime()
    if type(os) == "table" and type(os.time) == "function" then
        local ok, t = pcall(os.time)
        if ok and tonumber(t) then return tonumber(t) end
    end
    return 0
end

function InWorld()
    local ok, tile = pcall(GetTile, 0, 0)
    return ok and tile ~= nil
end

function SafeNick()
    local ok, me = pcall(GetLocal)
    if ok and me and me.name then
        local n = tostring(me.name):gsub("`.", "")
        return n:match("%S+") or "Unknown"
    end
    return "Unknown"
end

function SafeWorldName()
    local ok, w = pcall(GetWorld)
    if ok and w and w.name then return tostring(w.name) end
    return "Unknown"
end

function GetGems()
    local ok, info = pcall(GetPlayerInfo)
    if ok and info and tonumber(info.gems) then return tonumber(info.gems) end
    return 0
end

function FDot(num)
    local n = math.floor(tonumber(num) or 0)
    local s = tostring(n)
    local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
    return (out:gsub("^%.", ""))
end

function FTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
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
    end
    return string.format("%ss", seconds)
end

function SleepStop(ms)
    local left = tonumber(ms) or 0
    while left > 0 and ScriptRunning do
        local step = left > 250 and 250 or left
        Sleep(step)
        left = left - step
    end
end

function WaitConnected(ms)
    local left = tonumber(ms) or 0
    while left > 0 and ScriptRunning and InWorld() do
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

function SendWebhook(data)
    if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" or not data then return false end
    if type(MakeRequest) == "function" then
        local first = (WebhookAPIVersion == "new") and WebhookPostNew or WebhookPostLegacy
        local second = (WebhookAPIVersion == "new") and WebhookPostLegacy or WebhookPostNew
        if first(WebhookUrl, data) then
            Log("Webhook sent.")
            return true
        end
        if second(WebhookUrl, data) then
            WebhookAPIVersion = (WebhookAPIVersion == "new") and "legacy" or "new"
            Log("Webhook sent.")
            return true
        end
        Log("`4Webhook MakeRequest failed.")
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

function BuildEmbed(title, color, fields, footerText)
    local parts = {}
    for _, f in ipairs(fields or {}) do
        parts[#parts + 1] = string.format(
            '{"name":"%s","value":"%s","inline":%s}',
            esc(f.name), esc(f.value), f.inline and "true" or "false"
        )
    end
    local colorPart = ""
    if color ~= nil then
        colorPart = '"color":' .. tostring(tonumber(color) or 0) .. ','
    end
    return '{"embeds":[{"title":"' .. esc(title) .. '",'
        .. colorPart
        .. '"fields":[' .. table.concat(parts, ",") .. '],'
        .. '"footer":{"text":"' .. esc(footerText or WebhookFooter or "") .. '"}'
        .. ',"thumbnail":{"url":"https://raw.githubusercontent.com/RhnEpshuggerson/epshax-script/main/tenor.png"}}]}'
end

function UptimeSeconds()
    local now = SafeTime()
    if now > 0 and (StartTime or 0) > 0 then
        local up = now - StartTime
        if up < 0 then up = 0 end
        return up
    end
    return 0
end

function TotalText()
    return ((TotalSB or 0) > 0) and tostring(TotalSB) or "INF"
end

function SendStatusWebhook(title, color, statusName, statusValue)
    if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" then return end
    local fields = {
        {name = "Account", value = Nick or SafeNick(), inline = false},
        {name = "World", value = WorldName or SafeWorldName(), inline = false},
        {name = statusName or "Status", value = statusValue or "-", inline = false},
        {name = "Super Broadcasts Sent", value = tostring(SBSent or 0) .. " / " .. TotalText(), inline = false},
        {name = "Gems", value = FDot(GetGems()), inline = false},
        {name = "Uptime", value = FTime(UptimeSeconds()), inline = false},
    }
    pcall(function()
        SendWebhook(BuildEmbed(title, color, fields, WebhookFooter))
    end)
end

function SendSBWebhook(text, spent, gemsAfter)
    if not WebhookEnabled or not WebhookUrl or WebhookUrl == "" then return end
    local fields = {
        {name = "Account", value = Nick or SafeNick(), inline = false},
        {name = "World", value = WorldName or SafeWorldName(), inline = false},
        {name = "Status", value = string.format("SB Sent (%d/%s)", SBSent or 0, TotalText()), inline = false},
        {name = "Message", value = text or "-", inline = false},
        {name = "Gems", value = FDot(gemsAfter or GetGems()), inline = false},
        {name = "Gems Used", value = FDot(spent or 0), inline = false},
        {name = "Next SB Delay", value = string.format("%ds", math.floor((tonumber(DelaySB) or 0) / 1000)), inline = false},
        {name = "Uptime", value = FTime(UptimeSeconds()), inline = false},
    }
    pcall(function()
        SendWebhook(BuildEmbed("✅ SB LOG", 3066993, fields, WebhookFooter))
    end)
end

function BuildSBText(raw)
    local msg = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "" then return nil end
    local text = msg
    if not text:lower():find("^/sb%s") and text:lower() ~= "/sb" then
        text = "/sb " .. text
    end
    local tag = tostring(CustomTag or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if tag ~= "" then
        local candidate = text .. " " .. tag
        if #candidate <= MaxMessageLength then
            text = candidate
        else
            Log("`4CustomTag skipped: message is too long.")
        end
    end
    if #text > MaxMessageLength then
        text = text:sub(1, MaxMessageLength)
    end
    return text
end

function SendOneSB(text)
    local gemsBefore = GetGems()
    pcall(SendPacket, 2, "action|input\n|text|" .. text)
    SleepStop(300)
    local gemsAfter = GetGems()
    local spent = gemsBefore - gemsAfter
    if spent < 0 then spent = 0 end
    return spent, gemsAfter
end

RejoinTicks = 0
function RejoinReady()
    local intervalMs = math.max(1000, tonumber(RejoinInterval) or 15000)
    local now = SafeTime()
    if now > 0 then
        if now - LastJoinAt < math.floor(intervalMs / 1000) then return false end
        LastJoinAt = now
        return true
    end
    RejoinTicks = RejoinTicks + 1
    if RejoinTicks < math.max(1, math.floor(intervalMs / 500)) then return false end
    RejoinTicks = 0
    return true
end

function EnsureWorld()
    if InWorld() then
        if WasOut then
            SleepStop(2500)
            if not InWorld() then return false end
            WasOut = false
            WorldName = SafeWorldName()
            Nick = SafeNick()
            Log("`2Successfully Join World")
            TextOverlay("`2Reconnected to " .. WorldName)
            if WebhookReconnect then
                SendStatusWebhook("✅ SB LOG", 3066993, "Success Reconnect!",
                    "Back in " .. tostring(WorldName) .. ".")
            end
        end
        return true
    end
    if not WasOut then
        WasOut = true
        WaitingGems = false
        RejoinTicks = 0
        LastJoinAt = -1
        Log("Disconnected. Reconnecting...")
        TextOverlay("`4Disconnected. Reconnecting...")
        if WebhookReconnect then
            SendStatusWebhook("⚠️ SB LOG", 15158332, "Reconnecting...",
                "Disconnected. Trying to rejoin " .. tostring(WorldName) .. "...")
        end
    end
    if AutoRejoin and RejoinReady() then
        if WorldName and WorldName ~= "" and WorldName ~= "Unknown" then
            pcall(SendPacket, 3, "action|join_request\nname|" .. WorldName .. "\n|\ninvitedWorld|0")
        end
    end
    SleepStop(500)
    return false
end

function StartAutoSB()
    if not InWorld() then
        Log("`4Please enter a world before running this script!")
        TextOverlay("`4Please enter a world before running this script!")
        return
    end
    if type(SBMessages) ~= "table" then
        Log("`4SBMessages is empty. Add at least one message.")
        TextOverlay("`4SBMessages is empty.")
        return
    end
    local messages = {}
    for _, raw in ipairs(SBMessages) do
        local text = BuildSBText(raw)
        if text then messages[#messages + 1] = text end
    end
    if #messages == 0 then
        Log("`4SBMessages has no valid message. Add at least one message.")
        TextOverlay("`4SBMessages is empty.")
        return
    end
    ScriptRunning = true
    StartTime = SafeTime()
    Nick = SafeNick()
    WorldName = SafeWorldName()
    SBSent = 0
    WasOut = false
    WaitingGems = false
    RejoinTicks = 0
    LastJoinAt = -1
    local total = tonumber(TotalSB) or 0
    local delay = tonumber(DelaySB) or 60000
    if delay < 1000 then delay = 1000 end
    Log("Auto SB started | World: " .. WorldName .. " | Account: " .. Nick ..
        " | Messages: " .. #messages .. " | Total: " .. TotalText() ..
        " | Delay: " .. math.floor(delay / 1000) .. "s | Gems: " .. FDot(GetGems()))
    TextOverlay("Auto SB started (" .. TotalText() .. ")")
    SendStatusWebhook("✅ SB LOG", 3066993, "Auto SB Started",
        "Sending " .. tostring(total > 0 and total or "unlimited") ..
        " Super Broadcasts every " .. math.floor(delay / 1000) .. "s.")
    if (tonumber(StartDelay) or 0) > 0 then
        SleepStop(StartDelay)
    end

    local index = 0
    while ScriptRunning do
        if EnsureWorld() then
            local gems = GetGems()
            if MinGems > 0 and gems < MinGems then
                if not WaitingGems then
                    WaitingGems = true
                    Log("`4Waiting for gems reserve: " .. FDot(gems) .. "/" .. FDot(MinGems))
                end
                TextOverlay("Waiting for gems: " .. FDot(gems) .. "/" .. FDot(MinGems))
                SleepStop(1000)
            else
                if WaitingGems then
                    WaitingGems = false
                    Log("`2Gems reserve reached: " .. FDot(gems))
                end
                index = index % #messages + 1
                local text = messages[index]
                local spent, gemsAfter = SendOneSB(text)
                SBSent = SBSent + 1
                Log(string.format("SB Sent (%d/%s) | Gems: %s | Used: %s",
                    SBSent, TotalText(), FDot(gemsAfter), FDot(spent)))
                TextOverlay(string.format("SB Sent (%d/%s)", SBSent, TotalText()))
                SendSBWebhook(text, spent, gemsAfter)
                if total > 0 and SBSent >= total then
                    Log("`2All Super Broadcasts sent (" .. SBSent .. "/" .. total .. ").")
                    TextOverlay("`2Auto SB finished (" .. SBSent .. "/" .. total .. ")")
                    SendStatusWebhook("✅ SB LOG", 3066993, "SB Finished",
                        "All " .. total .. " Super Broadcasts were sent.")
                    break
                end
                WaitConnected(delay)
            end
        end
    end

    ScriptRunning = false
    Log("Auto SB stopped.")
end

ScriptRunning = false
SBSent = 0
WasOut = false
WaitingGems = false
StartTime = 0
Nick = "Unknown"
WorldName = "Unknown"

StartAutoSB()

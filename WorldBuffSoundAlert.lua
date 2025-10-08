local DomainName = 'TWB'
local LastTime = GetTime()
local WorldBuffMessages = {
    ["Major Mattingly"]         = { type = "Onyxia_Alliance",   yell = "Salute our heroes" },
    ["Field Marshal Afrasiabi"] = { type = "Nefarian_Alliance", yell = "Lord of Blackrock is slain" },
    ["Warlord Rendsak"]         = { type = "Onyxia_Horde",      yell = "Onyxia has been slain" },
    ["High Overlord Saurfang"]  = { type = "Nefarian_Horde",    yell = "Nefarian is slain" },
};
if (GetLocale() == "zhCN") then
    WorldBuffMessages = {
        ["玛丁雷少校"]          = { type = "Onyxia_Alliance",   yell = "向我们的英雄们致敬" },
        ["艾法希比元帅"]        = { type = "Nefarian_Alliance", yell = "黑石之王已经被干掉了" },
        ["督军伦萨克"]          = { type = "Onyxia_Horde",      yell = "奥妮克希亚已经被斩杀了" },
        ["萨鲁法尔大王"]        = { type = "Nefarian_Horde",    yell = "奈法利安被杀掉了" },
    };
end;

JoinTWBChannel = function()
    local joined = false
    local chanList = { GetChannelList() }
    local chanNums = table.getn(chanList)
    for i = 1, chanNums, 2 do
        print(chanList[i + 1])
        -- i: ID; i+1: name
        if chanList[i + 1] == DomainName then
            joined = true
            break
        end
    end

    if not joined then
        JoinChannelByName(DomainName)
    end
end

local JoinChannelFrame = CreateFrame("Frame");
JoinChannelFrame:RegisterEvent("VARIABLES_LOADED");
JoinChannelFrame:SetScript("OnEvent", function()
    JoinTWBChannel()
end);

local WorldBuffSenderFrame = CreateFrame("Frame");
WorldBuffSenderFrame:RegisterEvent("CHAT_MSG_MONSTER_YELL")
WorldBuffSenderFrame:RegisterEvent("CHAT_MSG_MONSTER_SAY")
WorldBuffSenderFrame:SetScript("OnEvent", function()
    -- arg2: the sender NPC name
    local expectedMessage = WorldBuffMessages[arg2]
    if not expectedMessage then
        return
    end
    -- arg1: the yell/say content
    if arg1 and string.find(arg1, expectedMessage.yell) then
        local ltime   = math.floor(GetTime()) + 18
        local msgType = expectedMessage.type
        SendChatMessage('Lightning:' .. ltime .. '@' .. msgType, 'CHANNEL', nil, GetChannelName(DomainName))
    end
end);

local WorldBuffReceiverFrame = CreateFrame("Frame");
WorldBuffReceiverFrame:RegisterEvent("CHAT_MSG_CHANNEL")
WorldBuffReceiverFrame:SetScript("OnEvent", function()
    if event == "CHAT_MSG_CHANNEL" and arg9 == DomainName then
        local msg = arg1
        if msg and string.len(msg) > 0 then
            local _, _, msg_type = string.find(msg, '(%a+):.+')
            if msg_type == 'Lightning' then --闪电报警
                local _, _, serverTime, key = string.find(msg, 'Lightning:(%d*)@(%a+_%a+)')
                if key then
                    local faction = UnitFactionGroup("player")
                    if serverTime - LastTime > 20 and  string.find(key, faction) then
                        PlaySoundFile("sound\\interface\\PVPFlagTakenHordeMono.wav");
                        SendChatMessage(key, "SAY");
                        LastTime = serverTime
                    end
                end
            end
        end
    end
end);

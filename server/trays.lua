local config = st.require "config"

local busy = {}

local function setTray(index, key, value)
    local states = GlobalState.Mani_Un_Trays
    states[index][key] = value
    GlobalState.Mani_Un_Trays = states
end

local function isNearTray(src, index)
    local location = config.trays.locations[index]
    return #(GetEntityCoords(GetPlayerPed(src)) - location.xyz) < 3.0
end

local function formatMoney(amount)
    return tostring(amount):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end

local function notify(src, description, notifyType)
    st.notify(src, {
        title = config.notify.title,
        description = description,
        type = notifyType,
        position = config.notify.position,
        duration = config.notify.duration,
    })
end

CreateThread(function()
    local states = {}
    local types = config.trays.types

    for index = 1, #config.trays.locations do
        states[index] = { type = types[math.random(#types)], taken = false, busy = false }
    end

    GlobalState.Mani_Un_Trays = states
end)

RegisterNetEvent("unheist:server:startTray", function(index)
    local src = source
    local states = GlobalState.Mani_Un_Trays
    local state = states and states[index]

    if not state or state.taken or busy[index] then return end
    if not Heist.crew[src] or not Heist.vaultOpened or not isNearTray(src, index) then return end

    busy[index] = { source = src, startedAt = GetGameTimer() }
    setTray(index, "busy", true)

    TriggerClientEvent("unheist:client:grabTray", src, index)
end)

RegisterNetEvent("unheist:server:finishTray", function(index, completed)
    local src = source
    local grab = busy[index]
    if not grab or grab.source ~= src then return end

    busy[index] = nil
    setTray(index, "busy", false)

    if not completed or not isNearTray(src, index) then return end
    if GetGameTimer() - grab.startedAt < config.trays.grabTime then return end

    local user = st["framework-bridge"]:getUser(src)
    if not user then return end

    local amount = math.random(config.trays.minReward, config.trays.maxReward)

    user:addMoney(config.trays.account, amount)
    setTray(index, "taken", true)

    notify(src, ("You grabbed $%s"):format(formatMoney(amount)), "success")
end)

AddEventHandler("playerDropped", function()
    local src = source

    for index, grab in pairs(busy) do
        if grab.source == src then
            busy[index] = nil
            setTray(index, "busy", false)
        end
    end
end)

local config = st.require "config"

local trays = {}

local function getTrayState(index)
    local states = GlobalState.Mani_Un_Trays
    return states and states[index]
end

local function deleteTrays()
    for index, tray in pairs(trays) do
        if DoesEntityExist(tray.object) then DeleteEntity(tray.object) end
        trays[index] = nil
    end
end

local function spawnTray(index)
    local location = config.trays.locations[index]
    local state = getTrayState(index)
    if not state then return end

    local model = config.trays.models[state.type][state.taken and "empty" or "full"]
    local current = trays[index]

    if current and current.model == model and DoesEntityExist(current.object) then return end
    if current and DoesEntityExist(current.object) then DeleteEntity(current.object) end

    local hash = st.requestModel(model)
    local object = CreateObject(hash, location.x, location.y, location.z, false, false, false)

    SetEntityHeading(object, location.w)
    PlaceObjectOnGroundProperly(object)
    FreezeEntityPosition(object, true)
    SetModelAsNoLongerNeeded(hash)

    trays[index] = { object = object, model = model }
end

local function isNearTrays()
    return #(GetEntityCoords(cache.ped) - config.trays.locations[1].xyz) < config.trays.spawnDistance
end

local refreshing = false

local function refreshTrays()
    if refreshing then return end
    refreshing = true

    if isNearTrays() then
        for index = 1, #config.trays.locations do
            spawnTray(index)
        end
    else
        deleteTrays()
    end

    refreshing = false
end

CreateThread(function()
    for index = 1, #config.trays.locations do
        local location = config.trays.locations[index]

        st.create3DTextUIOnCoords(("un_tray_%s"):format(index), {
            {
                id = "grab_tray",
                text = "Grab loot",
                coords = location.xyz + vec3(0.0, 0.0, 1.0),
                displayDist = config.interaction.displayDist,
                interactDist = 1.5,
                key = config.interaction.key,
                keyNum = config.interaction.keyNum,
                canInteract = function()
                    local state = getTrayState(index)
                    return next(Heist) and Heist.vaultOpened and state and not state.taken and not state.busy
                end,
                onSelect = function()
                    TriggerServerEvent("unheist:server:startTray", index)
                end
            }
        })
    end

    while true do
        refreshTrays()
        Wait(1000)
    end
end)

AddStateBagChangeHandler("Mani_Un_Trays", "global", function()
    SetTimeout(0, refreshTrays)
end)

RegisterNetEvent("unheist:client:grabTray", function(index)
    local location = config.trays.locations[index]
    if not location then return end

    TaskTurnPedToFaceCoord(cache.ped, location.x, location.y, location.z, 1000)
    Wait(1000)

    local completed = st.progressBar({
        label = "Grabbing loot",
        duration = config.trays.grabTime,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = "anim@heists@ornate_bank@grab_cash", clip = "grab", flag = 1 },
    })

    TriggerServerEvent("unheist:server:finishTray", index, completed and true or false)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then deleteTrays() end
end)

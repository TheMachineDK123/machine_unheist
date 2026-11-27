local config = st.require "config"

local function syncWall()
    local handle = GetRayfireMapObject(7.25, -656.98, 17.14, 50.0, "des_finale_tunnel")
    local handle2 = GetRayfireMapObject(7.25, -656.98, 17.14, 50.0, "des_finale_vault")
    SetStateOfRayfireMapObject(handle, 4)
    SetStateOfRayfireMapObject(handle2, 4)
    Wait(100)
	SetStateOfRayfireMapObject(handle, 6)
	SetStateOfRayfireMapObject(handle2, 6)
end

local function drillWall(cutter)
    cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", 17.82935, -655.7859, 17.53649, -2.166965, -0.006385, 90.21768,
        29.27551, true, 2)
    SetCamParams(cam, 17.83112, -656.2527, 17.53645, -2.166965, -0.006385, 90.21768, 29.27551, 7000, 0, 0, 2)
    RenderScriptCams(true, false, 3000, true, false, 0)

    PrepareMusicEvent('FH2B_DRILL_START')

    while not LoadStream("DRILL_WALL", "BIG_SCORE_3B_SOUNDS") do
        LoadStream("DRILL_WALL", "BIG_SCORE_3B_SOUNDS")
        Wait(25)
    end

    while not HasVehicleRecordingBeenLoaded(551, 'finheistb') do
        RequestVehicleRecording(551, 'finheistb')
        Wait(25)
    end

    PlayStreamFrontend()
    StartAudioScene('BS_2B_VAULT_RAYFIRE')
    TriggerMusicEvent("FH2B_DRILL_START");
    FreezeEntityPosition(cutter, true)
    StartPlaybackRecordedVehicle(cutter, 551, 'finheistb', false)
    ForcePlaybackRecordedVehicleUpdate(cutter, false)
    SetVehicleActiveDuringPlayback(cutter, true)
    ResetVehicleWheels(cutter, false)
    SetPlaybackSpeed(cutter, 0.55)

    print(GetEntityCoords(cutter))

    Wait(2000)

    SetCamParams(cam, 0.046478, -670.565, 15.83248, 3.964742, 0.0234, -32.68171, 33.15422, 0, 1, 1, 2)
    SetCamParams(cam, -0.497207, -671.4125, 15.76269, 7.658487, 0.023399, -33.58463, 33.15422, 20000, 3, 3, 2)

    Wait(14000)

    RenderScriptCams(false, false, 0, 1, 0)
    DestroyCam(cam, false)
    FreezeEntityPosition(cutter, false)
end

local function canBreakWall()
    return Heist.cellAOpened and Heist.cellBOpened and not Heist.breached
end

local function notify(description, notifyType)
    st.notify({
        title = config.notify.title,
        description = description,
        type = notifyType,
        position = config.notify.position,
        duration = config.notify.duration,
    })
end

local function isCutter(vehicle)
    return vehicle and GetEntityModel(vehicle) == joaat("cutter")
end

local function watchCutter(vehicle)
    local target = config.cutter.breachCoords
    local radius = config.cutter.breachRadius
    local warned = false
    local prompting = false

    local function setPrompt(state)
        if state == prompting then return end
        prompting = state

        if state then
            st.showTextUI({ keyText = config.interaction.key, displayText = "Start cutting" })
        else
            st.hideTextUI()
        end
    end

    while GetVehiclePedIsIn(PlayerPedId(), false) == vehicle and not Heist.breached do
        if config.debug then
            DrawMarker(1, target.x, target.y, target.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius * 2, radius * 2, 2.0, 255, 0, 0, 100, false, false, 2, false, nil, nil, false)
        end

        local inRange = #(GetEntityCoords(vehicle) - target) <= radius

        if inRange and canBreakWall() then
            setPrompt(true)
            DisableControlAction(0, 86, true) -- Horn shares the E key in vehicles

            if IsControlJustReleased(0, config.interaction.keyNum) or IsDisabledControlJustReleased(0, 86) then
                setPrompt(false)
                TriggerServerEvent("unheist:server:breachWall")
                return
            end
        else
            setPrompt(false)

            if not inRange then
                warned = false
            elseif not warned then
                warned = true
                notify(next(Heist) and "Both cells must be opened before you can breach the wall" or "You are not part of the heist", "error")
            end
        end

        Wait((inRange or config.debug) and 0 or 250)
    end

    setPrompt(false)
end

st.onCache("vehicle", function(newVehicle)
    if not isCutter(newVehicle) then return end

    watchCutter(newVehicle)
end)

CreateThread(function()
    Wait(1000)

    if isCutter(cache.vehicle) then watchCutter(cache.vehicle) end
end)

RegisterNetEvent("unheist:client:syncBreach", function(cutterSource)
    local playerId = cache.playerId
    local playerSource = GetPlayerServerId(playerId)

    if playerSource == cutterSource then CreateThread(function() drillWall(cache.vehicle) end) end
    CreateThread(syncWall)
end)

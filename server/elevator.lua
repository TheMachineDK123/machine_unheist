local config = st.require "config"
local elevators = st.require "data.elevators"

GlobalState.Mani_Un_ElevatorBusy = false

local cooldown = false

RegisterNetEvent('unheist:server:takeElevator', function(id, players)
    local src = source
    local elevator = elevators[id]
    if not elevator then return end

    if cooldown then
        return st.notify(src, {
            title = config.notify.title,
            description = "The elevator is on cooldown",
            type = "error",
            position = config.notify.position,
            duration = config.notify.duration,
        })
    end

    local user = st["framework-bridge"]:getUser(src)
    local jobName = user and user:getJobName()
    if not jobName then return end

    if jobName ~= config.policeJob and elevator.name == "un_elevator_entrance" then
        Heist:add(src)

        for i = 1, #players do
            local target = tonumber(players[i].source)
            local ped = target and GetPlayerPed(target)

            if ped and ped ~= 0 and #(GetEntityCoords(ped) - elevator.coords) < 10.0 then
                local targetUser = st["framework-bridge"]:getUser(target)

                if targetUser and targetUser:getJobName() ~= config.policeJob then
                    Heist:add(target)
                end
            end
        end
    end

    if not Heist.overwritten then
        if jobName ~= config.policeJob and not Heist.entered then
            Heist:set("entered", true)
        elseif jobName == config.policeJob and Heist.entered then
            Heist:set("overwritten", true)
        end
    end

    for i = 1, #players do
        local player = players[i]

        TriggerClientEvent('unheist:client:takeElevator', player.source, id)
    end

    TriggerClientEvent('unheist:client:doorTimeout', -1)

    cooldown = true
    SetTimeout(10000, function()
        cooldown = false
    end)
end)

local doors = st.require "data.doors"

RegisterNetEvent('unheist:client:setDoor', function(key, state)
    Doors.set(key, state)
end)

RegisterNetEvent('unheist:client:doorTimeout', function()
    Doors.set("un_elevator_entrance", 1)
    Doors.set("un_elevator_exit", 1)

    SetTimeout(7500, function()
        Doors.set("un_elevator_entrance", 0)
        Doors.set("un_elevator_exit", 0)
    end)
end)

CreateThread(function()
    for i = 1, #doors do
        local door = doors[i]
        Doors.add(door)
    end
end)

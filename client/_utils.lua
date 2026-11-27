-- Local replacements for helpers that previously came from jet-lib

---------------------------------------------------------------------
-- Doors
---------------------------------------------------------------------
local doorHashes = {}

Doors = {}

---@param door { key: string, default?: integer, holdOpen?: boolean, model?: integer, coords?: vector3, double?: { model: integer, coords: vector3 }[] }
function Doors.add(door)
    local entries = door.double or { door }
    local hashes = {}

    for i = 1, #entries do
        local entry = entries[i]
        local hash = joaat(("mani_unheist_%s_%s"):format(door.key, i))

        AddDoorToSystem(hash, entry.model, entry.coords.x, entry.coords.y, entry.coords.z, false, false, false)

        if door.holdOpen then
            DoorSystemSetHoldOpen(hash, true)
        end

        hashes[#hashes + 1] = hash
    end

    doorHashes[door.key] = hashes

    if door.default ~= nil then
        Doors.set(door.key, door.default)
    end
end

---@param key string
---@param state integer 0 = unlocked, 1 = locked
function Doors.set(key, state)
    local hashes = doorHashes[key]
    if not hashes then return end

    for i = 1, #hashes do
        DoorSystemSetDoorState(hashes[i], state, false, false)
    end
end

---------------------------------------------------------------------
-- Box zones
---------------------------------------------------------------------
local BoxZoneClass = {}
BoxZoneClass.__index = BoxZoneClass

---@param point vector3
---@return boolean
function BoxZoneClass:contains(point)
    local rel = point - self.coords
    local rad = math.rad(-self.rotation)
    local cosRad, sinRad = math.cos(rad), math.sin(rad)

    local x = rel.x * cosRad - rel.y * sinRad
    local y = rel.x * sinRad + rel.y * cosRad

    return math.abs(x) <= self.size.x / 2
        and math.abs(y) <= self.size.y / 2
        and math.abs(rel.z) <= self.size.z / 2
end

---@param data { coords: vector3, size: vector3, rotation?: number, onEnter?: function, onExit?: function }
function BoxZone(data)
    local zone = setmetatable({
        coords = data.coords,
        size = data.size,
        rotation = data.rotation or 0.0,
        onEnter = data.onEnter,
        onExit = data.onExit,
        inside = false,
    }, BoxZoneClass)

    if zone.onEnter or zone.onExit then
        CreateThread(function()
            while true do
                local isInside = zone:contains(GetEntityCoords(cache.ped))

                if isInside ~= zone.inside then
                    zone.inside = isInside

                    local handler = isInside and zone.onEnter or zone.onExit
                    if handler then handler(zone) end
                end

                Wait(250)
            end
        end)
    end

    return zone
end

---------------------------------------------------------------------
-- Players
---------------------------------------------------------------------

---@param coords vector3
---@param maxDistance number
---@param includeSelf? boolean
---@return { id: integer }[]
function GetNearbyPlayers(coords, maxDistance, includeSelf)
    local players = {}
    local activePlayers = GetActivePlayers()

    for i = 1, #activePlayers do
        local playerId = activePlayers[i]

        if includeSelf or playerId ~= cache.playerId then
            local playerCoords = GetEntityCoords(GetPlayerPed(playerId))

            if #(coords - playerCoords) <= maxDistance then
                players[#players + 1] = { id = playerId }
            end
        end
    end

    return players
end

---@return string?
function GetPlayerJobName()
    local ok, jobName = pcall(function()
        return st["framework-bridge"]:GetJobName()
    end)

    return ok and jobName or nil
end

---------------------------------------------------------------------
-- Scenes
---------------------------------------------------------------------

---Plays a phone "hacking" animation and calls `cb(endAnim)`. Call `endAnim(success)` to stop it.
---@param cb fun(endAnim: fun(success: boolean))
function HackPhoneScene(cb)
    local playerPed = cache.ped
    local dict = "cellphone@"
    local phoneModel = joaat("prop_npc_phone_02")

    st.requestAnimDict(dict)
    st.requestModel(phoneModel)

    local phone = CreateObject(phoneModel, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(phone, playerPed, GetPedBoneIndex(playerPed, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

    TaskPlayAnim(playerPed, dict, "cellphone_text_in", 8.0, -8.0, -1, 50, 0.0, false, false, false)
    Wait(1000)
    TaskPlayAnim(playerPed, dict, "cellphone_text_read_base", 8.0, -8.0, -1, 49, 0.0, false, false, false)
    Wait(1500)

    local finished = false

    local function endAnim(success)
        if finished then return end
        finished = true

        TaskPlayAnim(playerPed, dict, "cellphone_text_out", 8.0, -8.0, -1, 50, 0.0, false, false, false)
        Wait(700)

        StopAnimTask(playerPed, dict, "cellphone_text_out", 1.0)
        DeleteEntity(phone)
        SetModelAsNoLongerNeeded(phoneModel)
        RemoveAnimDict(dict)
    end

    cb(endAnim)

    endAnim(false)
end

local config = st.require "config"

GlobalState.Mani_Un_VaultBusy = false

RegisterNetEvent("mani-unheist:server:plantBomb", function()
    if not Heist.crew[source] then return end

    GlobalState.Mani_Un_VaultBusy = true
end)

RegisterNetEvent("mani-unheist:server:openVault", function()
    if not Heist.crew[source] then return end

    GlobalState.Mani_Un_VaultBusy = false

    Heist:set("vaultOpened", true)

    TriggerClientEvent("unheist:client:setDoor", -1, "un_vault", 0)
end)

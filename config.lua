local config = {}

config.debug = false

config.debugData = { -- Uncommenting a step marks it as already done (its C4 interaction is then hidden)
    entered = true,
    -- vaultOpened = true,

    -- cellAOpened = true,
    -- cellBOpened = true,

    -- breached = false,

    -- overwritten = false,
}

config.policeJob = "police"

config.elevator = { -- Disabling all these options basically creates an semi-seamless elevator transition (Nearby players might flicker as they teleport)
    randomAnimation = false,
    fadeOut = true,
    shake = false,
    sound = true,
    camera = false,
}

config.interaction = { -- st_libs 3D interaction
    key = "E",      -- Key shown in the prompt
    keyNum = 38,    -- Control id listened to (38 = E)
    displayDist = 5.0, -- Distance before the pin marker is shown
}

config.notify = { -- st_libs notifications
    title = "Union Depository",
    position = "top-right",
    duration = 5000,
}

config.cellTimeout = 5000

config.vault = {
    timeout = 5000, -- ms from planting the explosives until the vault door blows
    explosionDamage = false, -- true = the explosion can hurt/kill players nearby
}

config.cutter = {
    coords = vec4(25.18, -638.87, 16.0, 94.28),
    breachCoords = vec3(9.134248, -649.746765, 15.671272), -- Drive the cutter here to breach the wall
    breachRadius = 5.0,
    type = "server" -- "server" or "client" (server = cutter is spawned on server start serverside - client = cutter is spawned when the heist is started)
}

config.trays = { -- Loot trolleys behind the cell doors
    account = "black_money", -- ESX account the payout goes to (cash, bank, black_money)
    minReward = 700000,
    maxReward = 1700000,
    grabTime = 15000, -- ms
    spawnDistance = 60.0,
    types = { "cash", "gold" }, -- A random type is picked per trolley on resource start
    models = {
        cash = { full = "hei_prop_hei_cash_trolly_01", empty = "hei_prop_hei_cash_trolly_03" },
        gold = { full = "ch_prop_gold_trolly_01a", empty = "hei_prop_hei_cash_trolly_03" },
    },
    locations = {
        vec4(11.6551, -664.3770, 16.1306, 176.7157),
        vec4(-1.9788, -659.4475, 16.1306, 346.6533),
        vec4(-0.4006, -658.2441, 16.1306, 254.0681),
    },
}

return config

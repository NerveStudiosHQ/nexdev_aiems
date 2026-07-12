Config = {}
Config.Debug = false
Config.Framework = 'auto' -- 'auto', 'esx', 'qb', 'qbx'
Config.Language = 'en'
Config.Cost = 1000
Config.MaxActiveEMS = 2
Config.EMSCount = 1
Config.CallCooldown = 300000
Config.ReviveTime = 10000
Config.NPCDespawnTime = 30000
Config.ReviveAnimDict = 'mini@cpr@char_a@cpr_str'
Config.ReviveAnimName = 'cpr_pumpchest'

-- Which ambulance/revive system the AI EMS uses to bring a downed player back.
-- Set Config.Ambulance to one of the keys defined in Config.AmbulanceSystems below,
-- or add your own entry. Supported handler types:
--   'export'       -> exports[resource][method](targetId)          (server-side export)
--   'client_event' -> TriggerClientEvent(event, targetId)          (event fired on the target's client)
--   'server_event' -> TriggerEvent(event, targetId)                (event fired on the server)
Config.Ambulance = 'wasabi'

Config.AmbulanceSystems = {
    wasabi = {
        type = 'export',
        resource = 'wasabi_ambulance',
        method = 'RevivePlayer',
    },
    p_ambulancejob = {
        type = 'client_event',
        event = 'p_ambulancejob/client/death/revive',
    },
    esx_ambulancejob = {
        type = 'client_event',
        event = 'esx_ambulancejob:revive',
    },
    qb_hospital_revive = {
        type = 'client_event',
        event = 'hospital:client:RevivePlayer',
    },
    qb_hospital = {
        type = 'client_event',
        event = 'hospital:client:Revive',
    },
}

-- Force a crutch on the player after being revived (requires nex_crutchsystem)
Config.Crutch = {
    Enabled = true,
    Duration = 600,   -- seconds the crutch is force-locked (nil = nex_crutchsystem Config.ForceDuration)
    Label = 'EMS'     -- reason label shown by nex_crutchsystem
}

Config.UISystem = {
    Notify = 'ox',           -- 'ox'
}

Config.EMSModels = {
    's_m_m_paramedic_01',
    's_f_y_scrubs_01'
}

Config.BlacklistedJobs = {
    'gang'
}

Config.BlacklistedLocations = {
    {coords =  vector3(102.66, -1935.22, 20.80) , radius = 50.0, name = "Grove Street"}
}

Config.EMSBlip = {
    sprite = 61,
    color = 1,
    scale = 0.8,
    shortRange = true,
    name = "Local EMS"
}
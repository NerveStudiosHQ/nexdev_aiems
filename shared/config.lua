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
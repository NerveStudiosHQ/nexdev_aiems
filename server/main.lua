local Bridge = require('bridge.loader'):Load()
if not Bridge then return end
local activeEMSCalls = {}
local playerCooldowns = {}

    local function canPlayerCallEMS(source)
    local player = Bridge:GetPlayer(source)
    if not player then
        return false, _L('not_dead')
    end
    local isDead = lib.callback.await('nex_aiems:client:isPlayerDead', source)
    if not isDead then
        return false, _L('not_dead')
    end
    local job = Bridge:GetPlayerJob(source)
    if job then
        for _, blacklistedJob in ipairs(Config.BlacklistedJobs) do
            if job.name == blacklistedJob then
                return false, _L('blacklisted_job')
            end
        end
    end
    local emsCount = 0
    for _, jobName in ipairs({'ambulance', 'ems', 'doctor'}) do
        local onlineEMS = Bridge:GetOnlinePlayersWithJob(jobName)
        emsCount = emsCount + #onlineEMS
    end
    if emsCount >= 2 then
        return false, _L('ems_available', emsCount)
    end
    if #activeEMSCalls >= Config.MaxActiveEMS then
        return false, _L('max_active')
    end
    local currentTime = GetGameTimer()
    if playerCooldowns[source] and currentTime < playerCooldowns[source] then
        local timeRemaining = math.ceil((playerCooldowns[source] - currentTime) / 1000)
        return false, _L('on_cooldown', timeRemaining)
    end
    if not Bridge:HasMoney(source, Config.Cost, 'cash') and not Bridge:HasMoney(source, Config.Cost, 'bank') then
        return false, _L('insufficient_funds', Config.Cost)
    end
    local locationData = lib.callback.await('nex_aiems:client:getPlayerLocation', source)
    if locationData.inBlacklisted then
        return false, _L('blacklisted_location')
    end
    return true, nil
end

local function reviveViaConfig(source)
    local systemKey = Config.Ambulance
    local system = Config.AmbulanceSystems and Config.AmbulanceSystems[systemKey]
    if not system then
        Bridge.Debug(string.format("Config.Ambulance '%s' is not defined in Config.AmbulanceSystems", tostring(systemKey)), 'error')
        return false
    end
    if system.type == 'export' then
        if GetResourceState(system.resource) ~= 'started' then
            Bridge.Debug(string.format("Ambulance resource '%s' is not started", tostring(system.resource)), 'error')
            return false
        end
        exports[system.resource][system.method](exports[system.resource], source)
    elseif system.type == 'client_event' then
        TriggerClientEvent(system.event, source, source)
    elseif system.type == 'server_event' then
        TriggerEvent(system.event, source)
    else
        Bridge.Debug(string.format("Unknown ambulance system type '%s' for '%s'", tostring(system.type), tostring(systemKey)), 'error')
        return false
    end
    Bridge.Debug(string.format("Revived player %s via ambulance system '%s'", source, systemKey), 'success')
    return true
end

local function forceCrutch(source)
    if not Config.Crutch or not Config.Crutch.Enabled then return end
    if GetResourceState('nex_crutchsystem') ~= 'started' then
        Bridge.Debug("nex_crutchsystem is not started, skipping forced crutch", 'warning')
        return
    end
    exports.nex_crutchsystem:ForceCrutch(source, Config.Crutch.Duration, Config.Crutch.Label)
    Bridge.Debug(string.format("Forced crutch on player %s for %s seconds", source, tostring(Config.Crutch.Duration)), 'info')
end

local function processPayment(source)
    if Bridge:HasMoney(source, Config.Cost, 'cash') then
        Bridge:RemoveMoney(source, Config.Cost, 'cash')
        Bridge.Debug(string.format("Player %s paid $%s cash for Local EMS", source, Config.Cost), 'info')
        return true
    elseif Bridge:HasMoney(source, Config.Cost, 'bank') then
        Bridge:RemoveMoney(source, Config.Cost, 'bank')
        Bridge.Debug(string.format("Player %s paid $%s bank for Local EMS", source, Config.Cost), 'info')
        return true
    end
    return false
end

lib.callback.register('nex_aiems:server:canCallEMS', function(source)
    local canCall, reason = canPlayerCallEMS(source)
    if canCall then
        if processPayment(source) then
            activeEMSCalls[source] = {
                playerId = source,
                timestamp = GetGameTimer()
            }
            playerCooldowns[source] = GetGameTimer() + Config.CallCooldown
            Bridge.Notify(source, _L('auto_ems'), _L('ems_called'), 'success')
            Bridge.Debug(string.format("Player %s called Local EMS successfully", source), 'success')
            return true, nil
        else
            return false, _L('insufficient_funds', Config.Cost)
        end
    end
    return false, reason
end)

RegisterNetEvent('nex_aiems:server:revivePlayer', function()
    local source = source
    if not activeEMSCalls[source] then
        Bridge.Debug(string.format("Player %s tried to revive without calling EMS", source), 'warning')
        return
    end
    reviveViaConfig(source)
    forceCrutch(source)
    activeEMSCalls[source] = nil
    Bridge.Debug(string.format("Player %s was revived by Local EMS", source), 'success')
end)

RegisterNetEvent('nex_aiems:server:reviveWithWasabi', function()
    local source = source
    if not activeEMSCalls[source] then
        Bridge.Debug(string.format("Player %s tried to revive without calling EMS", source), 'warning')
        return
    end
    reviveViaConfig(source)
    forceCrutch(source)
    activeEMSCalls[source] = nil
    Bridge.Debug(string.format("Player %s was revived by Local EMS", source), 'success')
end)

AddEventHandler('playerDropped', function(reason)
    local source = source
    if activeEMSCalls[source] then
        activeEMSCalls[source] = nil
        Bridge.Debug(string.format("Cleaned up Local EMS call for disconnected player %s", source), 'info')
    end
    if playerCooldowns[source] then
        playerCooldowns[source] = nil
    end
end)

CreateThread(function()
    while true do
        Wait(60000)
        local currentTime = GetGameTimer()
        for playerId, callData in pairs(activeEMSCalls) do
            if currentTime - callData.timestamp > 300000 then
                activeEMSCalls[playerId] = nil
                Bridge.Debug(string.format("Cleaned up expired Local EMS call for player %s", playerId), 'info')
            end
        end
        for playerId, cooldownTime in pairs(playerCooldowns) do
            if currentTime > cooldownTime then
                playerCooldowns[playerId] = nil
            end
        end
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
    end
end)
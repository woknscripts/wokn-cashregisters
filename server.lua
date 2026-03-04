local ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('wokn-cash_register:removeLockpick', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if xPlayer then
        xPlayer.removeInventoryItem(Config.Lockpick, 1)
    end
end)

RegisterNetEvent('wokn-cash_register:alertPolice', function(registerId, coords)
    local xPlayers = ESX.GetExtendedPlayers('job', Config.PoliceJob)
    for _, xPolice in pairs(xPlayers) do
        TriggerClientEvent('wokn-cash_register:policeAlert', xPolice.source, coords)
    end
end)

RegisterNetEvent('wokn-cash_register:failedAttempt', function(coords)
    local xPlayers = ESX.GetExtendedPlayers('job', Config.PoliceJob)
    for _, xPolice in pairs(xPlayers) do
        TriggerClientEvent('wokn-cash_register:policeAlert', xPolice.source, coords)
    end
end)

RegisterNetEvent('wokn-cash_register:success', function(registerId)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    
    if not xPlayer then return end
    
    local reward = math.random(Config.MinReward, Config.MaxReward)
    xPlayer.addInventoryItem(Config.DirtyMoney, reward)
    
    print(('[wokn-cash-registers] Player %s (%s) robbed register #%d and received $%d dirty money'):format(
        xPlayer.getName(), xPlayer.identifier, registerId, reward
    ))
end)
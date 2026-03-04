local ESX = exports['es_extended']:getSharedObject()
local robbedRegisters = {}
local activeRobberies = {}

CreateThread(function()
    for i, register in ipairs(Config.Registers) do
        exports.ox_target:addSphereZone({
            coords = register.coords,
            radius = 0.5,
            options = {
                {
                    name = 'rob_register_' .. i,
                    icon = 'fas fa-mask',
                    label = 'Rob Cash Register',
                    item = Config.Lockpick,
                    canInteract = function()
                        return not robbedRegisters[i] and not activeRobberies[i]
                    end,
                    onSelect = function()
                        RobRegister(i, register.coords)
                    end
                }
            }
        })
    end
end)

function RobRegister(registerId, coords)
    if robbedRegisters[registerId] then
        lib.notify({
            title = 'Cash Register',
            description = 'This register has already been robbed',
            type = 'error'
        })
        return
    end

    if activeRobberies[registerId] then
        lib.notify({
            title = 'Cash Register',
            description = 'Someone is already robbing this register',
            type = 'error'
        })
        return
    end

    local hasLockpick = exports.ox_inventory:Search('count', Config.Lockpick)
    
    if hasLockpick < 1 then
        lib.notify({
            title = 'Cash Register',
            description = 'You need a lockpick to rob this register',
            type = 'error'
        })
        return
    end

    activeRobberies[registerId] = true

    local success = lib.skillCheck(Config.SkillCheck.difficulty, Config.SkillCheck.keys)
    
    if not success then
        lib.notify({
            title = 'Failed',
            description = 'You failed to pick the lock!',
            type = 'error'
        })
        activeRobberies[registerId] = nil
        TriggerServerEvent('wokn-cash_register:failedAttempt', coords)
        return
    end

    TriggerServerEvent('wokn-cash_register:removeLockpick')

    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    
    lib.requestAnimDict('mp_common_heist', 1000)
    
    TaskPlayAnim(ped, 'mp_common_heist', 'pick_door', 3.0, 3.0, -1, 1, 0, false, false, false)
    Wait(3000)
    ClearPedTasks(ped)
    
    TriggerServerEvent('wokn-cash_register:alertPolice', registerId, coords)
    
    lib.requestAnimDict('anim@heists@ornate_bank@grab_cash', 1000)
    
    TaskPlayAnim(ped, 'anim@heists@ornate_bank@grab_cash', 'grab', 8.0, 8.0, -1, 1, 0, false, false, false)
    
    if lib.progressCircle({
        duration = Config.RobberyTime,
        position = 'bottom',
        label = 'Robbing cash register...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        }
    }) then
        ClearPedTasks(ped)
        robbedRegisters[registerId] = true
        activeRobberies[registerId] = nil
        
        TriggerServerEvent('wokn-cash_register:success', registerId)
        
        SetTimeout(Config.Cooldown, function()
            robbedRegisters[registerId] = false
        end)
        
        lib.notify({
            title = 'Success',
            description = 'You successfully robbed the cash register!',
            type = 'success'
        })
    else
        ClearPedTasks(ped)
        activeRobberies[registerId] = nil
        lib.notify({
            title = 'Cancelled',
            description = 'You cancelled the robbery',
            type = 'error'
        })
    end
end

RegisterNetEvent('wokn-cash_register:policeAlert', function(coords)
    local PlayerData = ESX.GetPlayerData()
    
    if PlayerData.job.name == Config.PoliceJob then
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, 161)
        SetBlipScale(blip, 1.2)
        SetBlipColour(blip, 1)
        SetBlipAlpha(blip, 255)
        SetBlipAsShortRange(blip, false)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Cash Register Robbery")
        EndTextCommandSetBlipName(blip)
        
        SetBlipFlashes(blip, true)
        
        lib.notify({
            title = '911 Emergency',
            description = 'Cash register robbery in progress!',
            type = 'error',
            duration = 5000,
            position = 'top'
        })
        
        PlaySoundFrontend(-1, "Beep_Red", "DLC_HEIST_HACKING_SNAKE_SOUNDS", true)
        
        SetTimeout(Config.PoliceAlertDuration, function()
            RemoveBlip(blip)
        end)
    end
end)
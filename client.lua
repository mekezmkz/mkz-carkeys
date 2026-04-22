local regKeys = {}

function hasValidKey(plateRef)
    for k, v in ipairs(regKeys) do
        if tostring(v) == tostring(plateRef) then
            return true
        end
    end
    return false
end

RegisterNetEvent('mkz_sys:vehReg', function(plateData)
	if not hasValidKey(plateData) then
		table.insert(regKeys, plateData)
	end
end)

function toggleLockState()
    local playerPed = PlayerPedId()
    local veh, distance = ESX.Game.GetClosestVehicle()
    
    if distance <= 5.0 and distance > -1 and distance ~= -1 then
        local vehiclePlate = ESX.Math.Trim(GetVehicleNumberPlateText(veh))
        ESX.TriggerServerCallback('mkz_sys:verifyOwn', function(isOwner)
            if isOwner or hasValidKey(vehiclePlate) then
                local dict = 'anim@mp_player_intmenu@key_fob@'
                ESX.Streaming.RequestAnimDict(dict)
                TaskPlayAnim(playerPed, dict, 'fob_click_fp', 8.0, 8.0, -1, 48, 1, false, false, false)
                Citizen.Wait(125)
                local lockStatus = GetVehicleDoorLockStatus(veh)
                if lockStatus == 1 then 
                    NetworkRequestControlOfEntity(veh)

                    while not NetworkHasControlOfEntity(veh) do
                        NetworkRequestControlOfEntity(veh)
                        Wait(50)
                    end

                    SetVehicleDoorsLocked(veh, 2)
                    PlayVehicleDoorCloseSound(veh, 1)
                    ESX.ShowNotification(Config.Notify.closed,'success')
                elseif lockStatus == 2 then 
                    NetworkRequestControlOfEntity(veh)

                    while not NetworkHasControlOfEntity(veh) do
                        NetworkRequestControlOfEntity(veh)
                        Wait(50)
                    end

                    SetVehicleDoorsLocked(veh, 1)
                    PlayVehicleDoorOpenSound(veh, 0)
                    ESX.ShowNotification(Config.Notify.opened, 'warning')
                else
                    ESX.ShowNotification(Config.Notify.errorrr, 'error')
                end
            else
                ESX.ShowNotification(Config.Notify.notyour, 'error')
                return
            end
        end, vehiclePlate)
    else
        ESX.ShowNotification(Config.Notify.novehiclenearby, 'error')
        return
    end
end


RegisterCommand('_mkzToggleLock', toggleLockState)

RegisterKeyMapping('_mkzToggleLock', 'Open/Close Vehicle', 'keyboard', Config.OpenKey)

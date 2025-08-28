local ox = exports.ox_lib

local function isInZone()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    for _, loc in pairs(Config.Locations) do 
        if #(coords - loc.coords) <= loc.radius then
           return true
        end 
    end 
    return false
end

local function openExtrasMenu()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        lib.notify({title = 'Mistake', description = 'You need to be in a Vehicle!', type = 'error'}) -- You can edit 'Mistake' and 'You need to be in a Vehicle!' to change it to your own Language ;)
        return
    end

    if not isInZone()then
       lib.notify({title = 'Not available', description 'You are not in an extras area!', type = 'error'}) -- You can edit 'Not available and 'You are not in the extras Area!' to change it to your own Language ;)
       return
    end   

    local vehicle = GetVehiclePedIsIn(ped, false)

    local extrasOptions = {}
    for i = 0, 14 do
        if DoesExtraExist(vehicle, i) then
            local currentState = IsVehicleExtraTurnedOn(vehicle, i)
            table.insert(extrasOptions, {
                title = 'Extra' .. i,
                description = currentState and 'On' or 'Off', -- You can edit 'On' and 'Off' to change it to your own Language ;)
                icon = currentState and 'check-circle' or 'x-circle',
                onSelect = function()
                    SetVehicleExtra(vehicle, i, currentState and 1 or 0)
                    
                    lib.notify({
                        title = 'Extras',
                        description = 'Extra ' .. i .. (state ' Off' or ' On'), -- You can edit ' Off' and ' On' to change it to your own Language ;)
                        type = 'success'
                    })
                    openExtrasMenu()
                end
            })
        end
    end

    local liveryOptions = {}
    local liveryCount = GetVehicleLiveryCount(vehicle)
    if liveryCount > 0 then
        local current = GetVehicleLivery(vehicle)
        for l = 0, liveryCount - 1 do
            table.insert(liveryOptions, {
                title = 'Livery' .. l,
                description = 1 == current and 'Current' or '',
                icon = 1 == current and 'chekc-circle' or 'car',
                onSelect = function()
                    SetVehicleLivery(vehicle, l)
                    lib.notify({
                        title = 'Livery',
                        description = 'Livery ' .. l .. ' Applied', -- You can edit 'Livery ' and ' Applied' to change it to your own Language ;)
                        type = 'success'
                    })
                    openExtrasMenu()
                end
            })
        end
    else
        table.insert(liveryOptions, { title = 'No Liverys available', disabled = true}) -- You can edit 'No Liverys Available' to change it to your own Language ;)
    end

    lib.registerContext({
        id = 'extras_menu',
        title = 'Vehicle Extras & Liveries', -- You can edit 'Vehicle Extras & Liveries' to change it to your own Language ;)
        options = {
            { title = 'Extras', description = 'Extras on/off', icon = 'wrench', menu = 'extras_sub' }, -- You can edit 'Extras on/off' to change it to your own Language ;)
            { title = 'Liverys', description = 'Select Livery', icon = 'paletta', menu = 'livery_sub' } -- You can edit 'Select Livery' to change it to your own Language ;)
        }
    })
    
    lib.registerContext({ id = 'extras_sub', title = 'Extras', menu = 'extras_menu', options = extrasOptions })
    lib.registerContext({ id = 'livery_sub', title = 'Liverys', menu = 'extras_menu', options  = liveryOptions })

    lib.showContext('extras_menu')
end

RegisterCommand('extrasmenu', function()
    openExtrasMenu()
end)

RegisterKeyMapping('extrasmenu', 'Open Extras & Liverys Menu', 'keyboard', Config.DefaultKey)  -- You can edit 'Open & Liverys Menu' to change it to your own Language ;)
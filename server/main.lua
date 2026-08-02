-- FiveM Interaction Kit - server
-- Validates confirmed interactions and sends a notification back to the
-- player. Kept intentionally small: this resource has no database and no
-- framework dependency, so there is nothing else to persist here.

local function debugPrint(message)
    if Config.Debug then
        print(('[interaction-kit] %s'):format(message))
    end
end

RegisterNetEvent('interactionkit:confirmInteraction')
AddEventHandler('interactionkit:confirmInteraction', function(pointIndex)
    local source = source

    if type(pointIndex) ~= 'number' then
        debugPrint(('player %s sent a non-numeric point index (%s)'):format(source, type(pointIndex)))
        return
    end

    local point = Config.Points[pointIndex]

    if not point then
        debugPrint(('player %s tried to confirm an unknown point index (%s)'):format(source, tostring(pointIndex)))
        return
    end

    local playerPed = GetPlayerPed(source)
    if playerPed and playerPed ~= 0 then
        local playerCoords = GetEntityCoords(playerPed)
        local distance = #(playerCoords - point.coords)
        local tolerance = point.radius + 3.0

        if distance > tolerance then
            debugPrint(('player %s confirmed "%s" from too far away (%.1fm)'):format(source, point.name, distance))
            return
        end
    end

    debugPrint(('player %s confirmed interaction at "%s"'):format(source, point.name))
    TriggerClientEvent('interactionkit:notify', source, ('Interaction confirmed: %s'):format(point.name))
end)

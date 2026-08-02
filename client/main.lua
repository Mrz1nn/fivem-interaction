-- FiveM Interaction Kit - client
-- Creates blips, markers and optional NPCs for every point in config.lua,
-- shows a prompt when the player is in range, and opens the NUI panel when
-- the configured key is pressed.

local createdBlips = {}
local createdPeds = {}
local registeredKeys = {}
local isNuiOpen = false
local activePointIndex = nil

-- Icon keys understood by web/script.js. Anything else falls back to 'info'.
local VALID_ICONS = { wrench = true, info = true, board = true, star = true }

local function debugPrint(message)
    if Config.Debug then
        print(('[interaction-kit] %s'):format(message))
    end
end

-- Blips ----------------------------------------------------------------------

local function createBlipForPoint(point)
    if not point.blip then return end

    local blip = AddBlipForCoord(point.coords.x, point.coords.y, point.coords.z)
    SetBlipSprite(blip, point.blip.sprite or 1)
    SetBlipColour(blip, point.blip.color or 0)
    SetBlipScale(blip, point.blip.scale or 0.8)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(point.blip.label or point.name or 'Interaction Point')
    EndTextCommandSetBlipName(blip)

    table.insert(createdBlips, blip)
end

-- Peds -------------------------------------------------------------------

local function createPedForPoint(point)
    if not point.ped or not point.ped.model then return end

    local modelHash = GetHashKey(point.ped.model)
    RequestModel(modelHash)

    local attempts = 0
    while not HasModelLoaded(modelHash) and attempts < 100 do
        Wait(10)
        attempts = attempts + 1
    end

    if not HasModelLoaded(modelHash) then
        debugPrint(('could not load ped model "%s" for point "%s"'):format(point.ped.model, point.name))
        return
    end

    local ped = CreatePed(4, modelHash, point.coords.x, point.coords.y, point.coords.z - 1.0, point.ped.heading or 0.0, false, true)

    if point.ped.invincible then
        SetEntityInvincible(ped, true)
        -- Keep the demo NPC static: no ragdolling, no fleeing, no death reaction.
        SetPedCanRagdoll(ped, false)
        SetPedFleeAttributes(ped, 0, false)
        SetPedDiesWhenInjured(ped, false)
    end
    if point.ped.freeze then
        FreezeEntityPosition(ped, true)
    end
    if point.ped.blockEvents then
        SetBlockingOfNonTemporaryEvents(ped, true)
    end
    if point.ped.scenario then
        TaskStartScenarioInPlace(ped, point.ped.scenario, 0, true)
    end

    SetModelAsNoLongerNeeded(modelHash)
    table.insert(createdPeds, ped)
end

-- World-space drawing ---------------------------------------------------------

local function drawText3D(x, y, z, text)
    local onScreen, screenX, screenY = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    SetTextScale(0.32, 0.32)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(text)
    DrawText(screenX, screenY)
end

local function drawMarkerForPoint(point)
    if not point.marker then return end

    local marker = point.marker
    local color = marker.color or { r = 90, g = 140, b = 255, a = 120 }
    local scale = marker.scale or { x = 1.0, y = 1.0, z = 0.4 }

    DrawMarker(
        marker.type or 1,
        point.coords.x, point.coords.y, point.coords.z - 0.9,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        scale.x, scale.y, scale.z,
        color.r, color.g, color.b, color.a or 120,
        false, true, 2, false, nil, nil, false
    )
end

-- NUI ----------------------------------------------------------------------

local function openInteractionUI(point, index)
    activePointIndex = index
    isNuiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        name = point.name,
        description = point.description,
        icon = VALID_ICONS[point.icon] and point.icon or 'info',
    })
    debugPrint(('opened NUI for point "%s"'):format(point.name))
end

local function closeInteractionUI()
    isNuiOpen = false
    activePointIndex = nil
    SetNuiFocus(false, false)
end

RegisterNUICallback('close', function(_, cb)
    closeInteractionUI()
    cb('ok')
end)

RegisterNUICallback('confirm', function(_, cb)
    if activePointIndex then
        TriggerServerEvent('interactionkit:confirmInteraction', activePointIndex)
    end
    closeInteractionUI()
    cb('ok')
end)

RegisterNetEvent('interactionkit:notify')
AddEventHandler('interactionkit:notify', function(message)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end)

-- Interaction keys -----------------------------------------------------------

local function findNearestPointForKey(keyName)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local nearestPoint, nearestIndex, nearestDistance = nil, nil, nil

    for index, point in ipairs(Config.Points) do
        if point.key == keyName then
            local distance = #(playerCoords - point.coords)
            if distance <= point.radius and (not nearestDistance or distance < nearestDistance) then
                nearestPoint, nearestIndex, nearestDistance = point, index, distance
            end
        end
    end

    return nearestPoint, nearestIndex
end

local function registerKeyMappingsFromConfig()
    for _, point in ipairs(Config.Points) do
        local keyName = point.key or 'E'

        if not registeredKeys[keyName] then
            registeredKeys[keyName] = true
            local commandName = 'interactionkit_key_' .. keyName

            RegisterCommand(commandName, function()
                if isNuiOpen then return end

                local nearPoint, nearIndex = findNearestPointForKey(keyName)
                if nearPoint then
                    openInteractionUI(nearPoint, nearIndex)
                end
            end, false)

            RegisterKeyMapping(commandName, 'Interact (FiveM Interaction Kit)', 'keyboard', keyName)
        end
    end
end

-- Main loop ------------------------------------------------------------------

local function drawPointIfInRange(point, playerCoords)
    local distance = #(playerCoords - point.coords)
    if distance > point.radius then return false end

    drawMarkerForPoint(point)

    if not isNuiOpen then
        local message = point.message or ('Press [%s] to interact'):format(point.key or 'E')
        drawText3D(point.coords.x, point.coords.y, point.coords.z + 0.9, message)
    end

    return true
end

CreateThread(function()
    for _, point in ipairs(Config.Points) do
        createBlipForPoint(point)
        createPedForPoint(point)
    end

    registerKeyMappingsFromConfig()
    debugPrint(('ready with %d interaction point(s)'):format(#Config.Points))

    -- Two-tier loop: the outer scan only runs a few times per second and
    -- checks the full point list (cheap, scales fine with many points). It
    -- only builds a short list of "nearby" points, which is what the inner
    -- loop polls every frame (required for smooth marker/text rendering).
    -- This keeps the per-frame cost tied to how many points are actually
    -- close to the player, not to the total number configured.
    while true do
        local playerCoords = GetEntityCoords(PlayerPedId())
        local nearby = {}

        for _, point in ipairs(Config.Points) do
            if #(playerCoords - point.coords) <= Config.CullDistance then
                nearby[#nearby + 1] = point
            end
        end

        if #nearby > 0 then
            local stillNearby = true

            while stillNearby do
                playerCoords = GetEntityCoords(PlayerPedId())
                stillNearby = false

                for _, point in ipairs(nearby) do
                    if #(playerCoords - point.coords) <= Config.CullDistance then
                        stillNearby = true
                        drawPointIfInRange(point, playerCoords)
                    end
                end

                Wait(0)
            end
        end

        Wait(250)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    for _, blip in ipairs(createdBlips) do
        RemoveBlip(blip)
    end

    for _, ped in ipairs(createdPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end

    if isNuiOpen then
        SetNuiFocus(false, false)
    end
end)

-- Test command: prints every configured point and the player's current
-- distance to it. Useful to confirm coordinates without teleporting blindly.
RegisterCommand('interactionkit_status', function()
    local playerCoords = GetEntityCoords(PlayerPedId())
    print(('[interaction-kit] %d point(s) configured'):format(#Config.Points))

    for index, point in ipairs(Config.Points) do
        local distance = #(playerCoords - point.coords)
        print(('  [%d] %s - %.1fm away (key: %s, radius: %.1f)'):format(index, point.name, distance, point.key, point.radius))
    end
end, false)

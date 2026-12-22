-- ─────────────────────────────────────────────
--  Admin Cleanup Menu  |  client/main.lua
-- ─────────────────────────────────────────────

local menuOpen = false

-- ── Toggle NUI ───────────────────────────────
local function toggleMenu(state)
    menuOpen = state
    SetNuiFocus(state, state)
    SendNUIMessage({ action = "toggle", show = state })
end

-- ── Command & Keybind ────────────────────────
RegisterCommand("admin", function()
    toggleMenu(not menuOpen)
end, false)

RegisterKeyMapping("admin", "Open Admin", "keyboard", "")

-- ── NUI Callbacks ─────────────────────────────
RegisterNUICallback("close", function(_, cb)
    toggleMenu(false)
    cb("ok")
end)

RegisterNUICallback("cleanVehicles", function(data, cb)
    TriggerServerEvent("DANIELGDM180_admin:cleanVehicles", tonumber(data.radius) or 0)
    cb("ok")
end)

RegisterNUICallback("cleanPeds", function(data, cb)
    TriggerServerEvent("DANIELGDM180_admin:cleanPeds", tonumber(data.radius) or 0)
    cb("ok")
end)

RegisterNUICallback("cleanProps", function(data, cb)
    TriggerServerEvent("DANIELGDM180_admin:cleanProps", tonumber(data.radius) or 0)
    cb("ok")
end)

RegisterNUICallback("cleanAll", function(data, cb)
    TriggerServerEvent("DANIELGDM180_admin:cleanAll", tonumber(data.radius) or 0)
    cb("ok")
end)

-- ── Request network control with timeout ──────
local function requestControl(entity, timeout)
    timeout = timeout or 2000
    local t = GetGameTimer()
    while not NetworkHasControlOfEntity(entity) do
        NetworkRequestControlOfEntity(entity)
        Wait(50)
        if GetGameTimer() - t > timeout then break end
    end
    return NetworkHasControlOfEntity(entity)
end

-- ── Safe delete: request control then delete ──
local function safeDelete(entity)
    if not DoesEntityExist(entity) then return false end
    -- For networked entities, request control first
    if NetworkGetEntityIsNetworked(entity) then
        if not requestControl(entity) then return false end
    end
    SetEntityAsMissionEntity(entity, true, true)
    DeleteEntity(entity)
    return true
end

-- ── Get entities by pool, optionally filtered by radius
local function getEntities(pool, radius)
    local all = GetGamePool(pool)
    if not radius or radius == 0 then return all end
    local myPos = GetEntityCoords(PlayerPedId())
    local out = {}
    for _, e in ipairs(all) do
        if DoesEntityExist(e) and #(GetEntityCoords(e) - myPos) <= radius then
            out[#out + 1] = e
        end
    end
    return out
end

-- ── Cleanup: Vehicles ─────────────────────────
RegisterNetEvent("DANIELGDM180_admin:doCleanVehicles")
AddEventHandler("DANIELGDM180_admin:doCleanVehicles", function(radius)
    local myPed    = PlayerPedId()
    local myVeh    = GetVehiclePedIsIn(myPed, false)
    local count    = 0
    local vehicles = getEntities("CVehicle", radius)

    for _, v in ipairs(vehicles) do
        if DoesEntityExist(v) and v ~= myVeh then
            -- Kick any peds out first so they don't hold ownership
            local seats = GetVehicleMaxNumberOfPassengers(v)
            for s = -1, seats - 1 do
                local occ = GetPedInVehicleSeat(v, s)
                if occ ~= 0 and DoesEntityExist(occ) and not IsPedAPlayer(occ) then
                    TaskLeaveVehicle(occ, v, 16)
                end
            end
            Wait(0)
            if safeDelete(v) then count = count + 1 end
        end
    end

    SendNUIMessage({ action = "notify", type = "success",
        message = ("Removed %d vehicle(s)"):format(count) })
end)

-- ── Cleanup: Peds ─────────────────────────────
RegisterNetEvent("DANIELGDM180_admin:doCleanPeds")
AddEventHandler("DANIELGDM180_admin:doCleanPeds", function(radius)
    local myPed = PlayerPedId()
    local count = 0
    local peds  = getEntities("CPed", radius)

    for _, p in ipairs(peds) do
        if DoesEntityExist(p) and p ~= myPed and not IsPedAPlayer(p) then
            -- Remove from vehicle if seated
            if IsPedInAnyVehicle(p, false) then
                TaskLeaveVehicle(p, GetVehiclePedIsIn(p, false), 16)
                Wait(0)
            end
            if safeDelete(p) then count = count + 1 end
        end
    end

    SendNUIMessage({ action = "notify", type = "success",
        message = ("Removed %d ped(s)"):format(count) })
end)

-- ── Cleanup: Props ────────────────────────────
RegisterNetEvent("DANIELGDM180_admin:doCleanProps")
AddEventHandler("DANIELGDM180_admin:doCleanProps", function(radius)
    local count = 0
    local objs  = getEntities("CObject", radius)

    for _, o in ipairs(objs) do
        if DoesEntityExist(o) then
            if safeDelete(o) then count = count + 1 end
        end
    end

    -- Also clean pickups
    local pickups = getEntities("CPickup", radius)
    for _, pk in ipairs(pickups) do
        if DoesEntityExist(pk) then
            RemovePickup(pk)
            count = count + 1
        end
    end

    SendNUIMessage({ action = "notify", type = "success",
        message = ("Removed %d prop(s)"):format(count) })
end)

-- ── Cleanup: All ──────────────────────────────
RegisterNetEvent("DANIELGDM180_admin:doCleanAll")
AddEventHandler("DANIELGDM180_admin:doCleanAll", function(radius)
    -- Run sequentially so control requests don't race
    local myPed = PlayerPedId()
    local myVeh = GetVehiclePedIsIn(myPed, false)
    local total = 0

    -- Peds first (they hold vehicle control)
    for _, p in ipairs(getEntities("CPed", radius)) do
        if DoesEntityExist(p) and p ~= myPed and not IsPedAPlayer(p) then
            if safeDelete(p) then total = total + 1 end
        end
        Wait(0)
    end

    -- Then vehicles
    for _, v in ipairs(getEntities("CVehicle", radius)) do
        if DoesEntityExist(v) and v ~= myVeh then
            if safeDelete(v) then total = total + 1 end
        end
        Wait(0)
    end

    -- Then props
    for _, o in ipairs(getEntities("CObject", radius)) do
        if DoesEntityExist(o) then
            if safeDelete(o) then total = total + 1 end
        end
        Wait(0)
    end

    for _, pk in ipairs(getEntities("CPickup", radius)) do
        if DoesEntityExist(pk) then
            RemovePickup(pk)
            total = total + 1
        end
    end

    SendNUIMessage({ action = "notify", type = "success",
        message = ("Cleaned %d entities"):format(total) })
end)

-- ── Notify from server ────────────────────────
RegisterNetEvent("DANIELGDM180_admin:notify")
AddEventHandler("DANIELGDM180_admin:notify", function(ntype, msg)
    SendNUIMessage({ action = "notify", type = ntype, message = msg })
end)

-- ── ESC closes menu ───────────────────────────
CreateThread(function()
    while true do
        Wait(menuOpen and 0 or 500)
        if menuOpen and IsControlJustPressed(0, 200) then
            toggleMenu(false)
        end
    end
end)

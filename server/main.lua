-- ─────────────────────────────────────────────
--  Admin Cleanup Menu  |  server/main.lua
-- ─────────────────────────────────────────────

-- ─────────────────────────────────────────────
--  CONFIG – edit this block to suit your server
-- ─────────────────────────────────────────────
local Config = {
    -- 1) ACE permissions (recommended for vanilla / vMenu servers).
    --    In server.cfg add:  add_ace group.admin cleanup.admin allow
    --    Also grants access to anyone with the "command" ace (most admin frameworks).
    useAce = true,

    -- 2) Dev / private server mode — skips ALL permission checks.
    --    Set to true while testing, false in production.
    devMode = false,

    -- 3) Hard-coded identifiers that are ALWAYS allowed regardless of other settings.
    --    Find yours in server console:  print(GetPlayerIdentifierByType(source,"steam"))
    superAdmins = {
        -- "steam:110000112345678",
        -- "license:abc123def456...",
    },
}
-- ─────────────────────────────────────────────

local function isAdmin(source)
    -- Server console is always allowed
    if source == 0 then return true end

    -- Dev mode bypasses everything
    if Config.devMode then return true end

    -- Hard-coded super-admins (any matching identifier grants access)
    for _, id in ipairs(Config.superAdmins) do
        for i = 0, GetNumPlayerIdentifiers(source) - 1 do
            if GetPlayerIdentifier(source, i) == id then
                return true
            end
        end
    end

    -- ACE permission check
    if Config.useAce then
        -- Explicit resource ace
        if IsPlayerAceAllowed(source, "cleanup.admin") then return true end
        -- Built-in "command" ace — granted by most admin frameworks (txAdmin, vMenu, etc.)
        if IsPlayerAceAllowed(source, "command") then return true end
    end

    -- QBCore fallback
    if GetResourceState("qb-core") == "started" then
        local ok, QBCore = pcall(function()
            return exports["qb-core"]:GetCoreObject()
        end)
        if ok and QBCore then
            local Player = QBCore.Functions.GetPlayer(source)
            if Player then
                local role = Player.PlayerData.permission
                if role == "admin" or role == "god" then return true end
            end
        end
    end

    -- ESX fallback
    if GetResourceState("es_extended") == "started" then
        local ok, ESX = pcall(function()
            return exports["es_extended"]:getSharedObject()
        end)
        if ok and ESX then
            local xPlayer = ESX.GetPlayerFromId(source)
            if xPlayer then
                local grp = xPlayer.getGroup()
                if grp == "admin" or grp == "superadmin" then return true end
            end
        end
    end

    return false
end

-- ── Cleanup: Vehicles ───────────────────────
RegisterNetEvent("adminCleanup:cleanVehicles")
AddEventHandler("adminCleanup:cleanVehicles", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("adminCleanup:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("adminCleanup:doCleanVehicles", src, radius or 0)
end)

-- ── Cleanup: Peds ────────────────────────────
RegisterNetEvent("adminCleanup:cleanPeds")
AddEventHandler("adminCleanup:cleanPeds", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("adminCleanup:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("adminCleanup:doCleanPeds", src, radius or 0)
end)

-- ── Cleanup: Props ────────────────────────────
RegisterNetEvent("adminCleanup:cleanProps")
AddEventHandler("adminCleanup:cleanProps", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("adminCleanup:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("adminCleanup:doCleanProps", src, radius or 0)
end)

-- ── Cleanup: Everything ──────────────────────
RegisterNetEvent("adminCleanup:cleanAll")
AddEventHandler("adminCleanup:cleanAll", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("adminCleanup:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("adminCleanup:doCleanAll", src, radius or 0)
end)

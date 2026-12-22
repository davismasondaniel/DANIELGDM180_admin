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

    return false
end

-- ── Cleanup: Vehicles ───────────────────────
RegisterNetEvent("DANIELGDM180_admin:cleanVehicles")
AddEventHandler("DANIELGDM180_admin:cleanVehicles", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("DANIELGDM180_admin:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("DANIELGDM180_admin:doCleanVehicles", src, radius or 0)
end)

-- ── Cleanup: Peds ────────────────────────────
RegisterNetEvent("DANIELGDM180_admin:cleanPeds")
AddEventHandler("DANIELGDM180_admin:cleanPeds", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("DANIELGDM180_admin:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("DANIELGDM180_admin:doCleanPeds", src, radius or 0)
end)

-- ── Cleanup: Props ────────────────────────────
RegisterNetEvent("DANIELGDM180_admin:cleanProps")
AddEventHandler("DANIELGDM180_admin:cleanProps", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("DANIELGDM180_admin:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("DANIELGDM180_admin:doCleanProps", src, radius or 0)
end)

-- ── Cleanup: Everything ──────────────────────
RegisterNetEvent("DANIELGDM180_admin:cleanAll")
AddEventHandler("DANIELGDM180_admin:cleanAll", function(radius)
    local src = source
    if not isAdmin(src) then
        TriggerClientEvent("DANIELGDM180_admin:notify", src, "error", "No permission.")
        return
    end
    TriggerClientEvent("DANIELGDM180_admin:doCleanAll", src, radius or 0)
end)

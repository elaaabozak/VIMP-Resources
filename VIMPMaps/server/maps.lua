local Config = Config.Maps
if not Config.Enabled then return end

-- VIMP maps, on the server: only the map icons (Config.Icons). The map itself is the engine's own, carried by
-- VI-Engine (Content\App\maps\tiles) and turned off with engine_map = off in server.cfg: nothing of it is
-- kept in this resource or sent to the players.
local res = GetCurrentResourceName()

-- The map icons (Config.Icons): small pictures, read once.
local icons
local function loadIcons()
    if icons then return end
    icons = {}
    for name, file in pairs(Config.Icons or {}) do
        local px, iw, ih = LoadResourceImage(res, file, 64)
        if px then
            icons[name] = { pixels = px, w = iw, h = ih }
        else
            print(('VIMPMaps: icon %s (%s) could not be read: %s'):format(name, file, tostring(iw)))
        end
    end
end

local gotAt = {}   -- player id -> when they last asked (each answer can be big: once per 30 s)
RegisterNetEvent('VIMPMaps:get', function()
    local src = source
    if gotAt[src] and GetGameTimer() - gotAt[src] < 30000 then return end
    gotAt[src] = GetGameTimer()
    loadIcons()
    TriggerClientEvent('VIMPMaps:icons', src, icons)
end)

AddEventHandler('playerDropped', function()
    gotAt[source] = nil
end)

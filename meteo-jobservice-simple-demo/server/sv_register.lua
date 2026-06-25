-- Register this job with meteo-jobtablet so it appears as an app on the tablet.
-- The tablet is a generic API: jobs self-register instead of being hardcoded in the
-- tablet config. Re-registers automatically if the tablet restarts.
local self = GetCurrentResourceName()

local function registerWithTablet()
    local jt = Rename.prefix .. 'jobtablet'
    if GetResourceState(jt) ~= 'started' then return end
    if type(Config.tablet) ~= 'table' then return end
    exports[jt]:RegisterJob({
        id = Config.tablet.id,
        resource = self, -- rename-safe: never hardcode the job resource name
        name = Config.tablet.name,
        icon = Config.tablet.icon,
        color = Config.tablet.color,
        clockIn = Config.tablet.clockIn,
        groupSupported = Config.tablet.groupSupported,
        tournaments = Config.tablet.tournaments,
    })
    DebugPrint('Registered with', jt)
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == self then registerWithTablet() end
end)
AddEventHandler('meteo-jobtablet:server:ready', registerWithTablet) -- tablet (re)started
CreateThread(registerWithTablet)                                     -- tablet already up

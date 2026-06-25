-- The tablet calls this on the player when AcceptTask returns a clientExport.
-- This is where your on-screen job starts (set a GPS route, draw a blip, spawn a car...).
exports('OnTaskAccepted', function(data)
    lib.notify({ type = 'inform', description = 'Task accepted - get to work!' })
end)

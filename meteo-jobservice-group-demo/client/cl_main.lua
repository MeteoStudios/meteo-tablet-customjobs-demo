-- The tablet calls this on the leader when AcceptTask returns a clientExport.
-- Start the leader's on-screen job here.
exports('OnTaskAccepted', function(data)
    lib.notify({ type = 'inform', description = 'Crew job started - lead the way!' })
end)

-- clientExport only reaches the leader, so the server tells each member directly when
-- the crew job starts and stops. Start/stop the member's on-screen job here.
RegisterNetEvent('meteo-jobservice-group-demo:client:startWork', function()
    lib.notify({ type = 'inform', description = 'Your crew started a job' })
end)

RegisterNetEvent('meteo-jobservice-group-demo:client:stopWork', function()
    lib.notify({ type = 'inform', description = 'The crew job ended' })
end)

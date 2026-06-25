Config = {}

Config.debug = true
Config.currency = GetConvar('meteo:currency', '$')

-- How this job shows up on the tablet. The tablet keeps no job info itself.
Config.tablet = {
    id = 'demojob',
    name = 'Demo Job',
    icon = 'construction',
    color = '#F5A623',
    clockIn = true,         -- dispatch job: clock in, accept tasks
    groupSupported = false, -- solo only
    -- Lets this job join the tablet's Tournaments. enabled = false hides it there.
    -- metricLabel = what one finished task counts as in the leaderboard ("10 jobs").
    tournaments = { enabled = true, metricLabel = 'jobs' },
}

-- NOTE: this is for the demo only - fake task timing and pay to give you an idea. In a
-- real job you swap the timers for real gameplay (driving, a minigame, deliveries...).
Config.task = {
    offerDelay = 2, -- seconds before a task is offered
    duration = 5,   -- seconds a task takes before it auto-finishes
    minPay = 150,
    maxPay = 400,
    xpMin = 20, xpMax = 40,
    repMin = 5, repMax = 12,
}

-- Career levels shown on the app. A real job saves a player's level to a database.
Config.levels = {
    { title = 'Trainee',    maxXp = 600,  perks = { 'Basic jobs' } },
    { title = 'Worker',     maxXp = 1500, perks = { 'Better pay' } },
    { title = 'Specialist', maxXp = 3000, perks = { 'Priority dispatch' } },
    { title = 'Expert',     maxXp = 6000, perks = { 'Bonus pay' } },
    { title = 'Master',     maxXp = 6000, perks = { 'Top pay' } },
}

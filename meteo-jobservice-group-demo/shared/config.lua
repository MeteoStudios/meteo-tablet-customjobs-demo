Config = {}

Config.debug = true
Config.currency = GetConvar('meteo:currency', '$')

-- groupSupported = true is the only real difference from the solo demo. It lets the
-- tablet show this job to players in a group and run group dispatch through it.
Config.tablet = {
    id = 'demogroupjob',
    name = 'Demo Group Job',
    icon = 'groups',
    color = '#9B6DFF',
    clockIn = true,
    groupSupported = true,
    -- Lets this job join the tablet's Tournaments. enabled = false hides it there.
    -- metricLabel = what one finished task counts as in the leaderboard ("10 jobs").
    tournaments = { enabled = true, metricLabel = 'jobs' },
}

-- NOTE: this is for the demo only - fake task timing and pay to give you an idea. In a
-- real job you swap the timers for real gameplay (driving, a minigame, deliveries...).
Config.task = {
    offerDelay = 2,
    duration = 5,
    minPay = 200,
    maxPay = 500,
    xpMin = 25, xpMax = 45,
    repMin = 6, repMax = 14,
}

-- Each crew member is paid this share of the leader's reward. 1.0 = the full amount.
Config.memberRewardPercent = 1.0

Config.levels = {
    { title = 'Trainee',    maxXp = 600,  perks = { 'Solo and crew jobs' } },
    { title = 'Worker',     maxXp = 1500, perks = { 'Better pay' } },
    { title = 'Specialist', maxXp = 3000, perks = { 'Priority dispatch' } },
    { title = 'Expert',     maxXp = 6000, perks = { 'Bonus pay' } },
    { title = 'Master',     maxXp = 6000, perks = { 'Top pay' } },
}

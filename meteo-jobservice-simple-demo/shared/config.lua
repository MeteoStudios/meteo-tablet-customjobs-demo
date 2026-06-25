Config = {}

Config.debug = true
Config.currency = GetConvar('meteo:currency', '$')

-- clockIn = false makes this a non-dispatch job: no clock-in, no tasks, no dispatch
-- panel. The app only shows level, stats, achievements and the leaderboard. You report
-- work to the tablet whenever the player does something (here: a /demosimplework command).
Config.tablet = {
    id = 'demosimplejob',
    name = 'Demo Simple Job',
    icon = 'agriculture',
    color = '#86E36B',
    clockIn = false,
    groupSupported = false,
    -- Lets this job join the tablet's Tournaments. enabled = false hides it there.
    -- metricLabel = what one bit of work counts as in the leaderboard ("10 harvests").
    tournaments = { enabled = true, metricLabel = 'harvests' },
}

-- Pay and xp for one bit of work. Only for the demo - a real job sets these from gameplay.
Config.work = {
    minPay = 40, maxPay = 90,
    xpMin = 10, xpMax = 20,
    repMin = 2, repMax = 5,
}

-- Career levels shown on the app. A real job saves a player's level to a database.
Config.levels = {
    { title = 'Beginner', maxXp = 400,  perks = { 'Basic tools' } },
    { title = 'Forager',  maxXp = 1000, perks = { 'Better pay' } },
    { title = 'Gardener', maxXp = 2200, perks = { 'Rare finds' } },
    { title = 'Botanist', maxXp = 4500, perks = { 'Top prices' } },
    { title = 'Master',   maxXp = 4500, perks = { 'Best pay' } },
}

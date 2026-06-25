-- meteo-jobservice-simple-demo
-- A non-dispatch job (clockIn = false). No clock-in, no tasks, no dispatch panel - the
-- tablet just shows level, stats, achievements and the leaderboard. You report work to
-- the tablet whenever the player does something. Here /demosimplework stands in for real
-- gameplay (a fishing catch, a harvest, a minigame...). See README.md.

local TABLET = Rename.prefix .. 'jobtablet'
local JOB_ID = Config.tablet.id
local MAX_LEVEL = #Config.levels

local progress = {} -- saved per player in a real job

local function money(amount)
    return Config.currency .. amount
end

local function getCitizenId(source)
    local player = exports.qbx_core:GetPlayer(source)
    return player and player.PlayerData.citizenid
end

local function getName(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then return 'Unknown' end
    local info = player.PlayerData.charinfo
    return info.firstname .. ' ' .. info.lastname
end

local function getProgress(source)
    local citizenid = getCitizenId(source)
    if not progress[citizenid] then
        progress[citizenid] = { name = getName(source), level = 1, xp = 0, jobs = 0, earned = 0 }
    end
    return progress[citizenid]
end

local function addXp(record, amount)
    record.xp = record.xp + amount
    while record.level < MAX_LEVEL and record.xp >= Config.levels[record.level].maxXp do
        record.xp = record.xp - Config.levels[record.level].maxXp
        record.level = record.level + 1
    end
end

-- Do one bit of work, pay the player, and report it to the tablet.
local function doWork(source)
    local citizenid = getCitizenId(source)
    if not citizenid then return end

    local pay = math.random(Config.work.minPay, Config.work.maxPay)
    local xp = math.random(Config.work.xpMin, Config.work.xpMax)
    local rep = math.random(Config.work.repMin, Config.work.repMax)

    exports.qbx_core:AddMoney(source, 'cash', pay, 'demosimplejob')

    local record = getProgress(source)
    record.jobs = record.jobs + 1
    record.earned = record.earned + pay
    addXp(record, xp)

    exports[TABLET]:AddEarnings(citizenid, pay)
    exports[TABLET]:AddReputation(citizenid, rep)
    exports[TABLET]:AddRecentActivity(citizenid, 'Did some work', Config.tablet.icon, Config.tablet.color)
    exports[TABLET]:AddTaskHistory(citizenid, {
        jobId = JOB_ID, jobName = Config.tablet.name, jobIcon = Config.tablet.icon, jobColor = Config.tablet.color,
        title = 'Harvest',
        breakdown = { label = 'Earnings', base = { { label = 'Value', value = money(pay) } }, totalLabel = 'Total', total = money(pay) },
        bonuses = {},
        totalEarned = money(pay),
        totalXp = '+' .. xp .. ' XP',
    })
    exports[TABLET]:IncrementAchievement(citizenid, 'demosimplejob_first', 1)
    exports[TABLET]:IncrementAchievement(citizenid, 'demosimplejob_busy', 1)
    exports[TABLET]:TrackTournamentProgress(source, JOB_ID, 1)

    TriggerClientEvent('ox_lib:notify', source, { type = 'success', description = 'Worked: +' .. money(pay) })
end

-- Stands in for real gameplay. A real job calls doWork() from a target, ped or minigame.
RegisterCommand('demosimplework', function(source)
    if source > 0 then doWork(source) end
end, false)

-- The tablet calls these on us. A non-dispatch job only needs these three (plus SetLevel).

exports('GetJobDataForPlayer', function(source)
    local record = getProgress(source)
    local level = Config.levels[record.level]
    return {
        level = record.level,
        maxLevel = MAX_LEVEL,
        title = level.title,
        subtitle = 'Use /demosimplework to do a bit of work',
        xp = record.xp,
        maxXp = level.maxXp,
        currentPerks = level.perks,
        nextPerks = record.level < MAX_LEVEL and Config.levels[record.level + 1].perks or {},
        stats = {
            { label = 'Harvests', value = record.jobs },
            { label = 'Earned',   value = money(record.earned) },
        },
    }
end)

exports('GetAchievements', function()
    return Config.achievements
end)

exports('GetRankings', function(citizenid)
    local board = {}
    for id, record in pairs(progress) do
        board[#board + 1] = { name = record.name, level = record.level, score = record.earned, isPlayer = id == citizenid }
    end
    table.sort(board, function(a, b) return a.score > b.score end)
    for rank, row in ipairs(board) do
        row.rank, row.id = rank, rank
    end
    return board
end)

exports('SetLevel', function(source, level)
    local record = getProgress(source)
    record.level = math.max(1, math.min(level, MAX_LEVEL))
    record.xp = 0
    return true
end)

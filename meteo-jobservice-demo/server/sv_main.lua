-- meteo-jobservice-demo
-- A simple solo dispatch job for meteo-jobtablet. The tablet draws the UI and tracks
-- stats; this script runs the job and pays the player. The work is faked with timers
-- so you can see the whole loop - replace it with your own gameplay. See README.md.

local TABLET = Rename.prefix .. 'jobtablet'
local JOB_ID = Config.tablet.id
local MAX_LEVEL = #Config.levels

-- Players on the clock right now. phase is 'waiting', 'available' or 'active'.
local working = {}
-- Player progress. A real job would load and save this from a database.
local progress = {}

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

-- Update this player's dispatch panel on the tablet.
-- The tablet only shows the Clock In button when hasVehicle is true. This job needs no
-- vehicle, so we always send true. If YOUR job needs a work vehicle, send true only when
-- the player has it - the tablet then shows "go get a vehicle from dispatch" until then.
local function setPanel(source, data)
    if data.hasVehicle == nil then data.hasVehicle = true end
    exports[TABLET]:UpdateDispatchState(source, JOB_ID, data)
end

local function getProgress(source)
    local citizenid = getCitizenId(source)
    if not progress[citizenid] then
        progress[citizenid] = { name = getName(source), level = 1, xp = 0, tasks = 0, earned = 0 }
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

-- NOTE: demo only. Random places and pay so a task looks real. A real job uses real
-- pickup / dropoff spots and real gameplay instead.
local locations = { 'Vinewood', 'Sandy Shores', 'Mirror Park', 'Paleto Bay', 'Vespucci' }

-- Build one fake task. Returns the table the tablet shows and the pay we use later.
local function buildTask()
    local pay = math.random(Config.task.minPay, Config.task.maxPay)
    local task = {
        title = 'Service Call',
        payment = money(pay),
        steps = { 'Drive', 'Work', 'Done' },
        details = {
            { icon = 'place',      label = 'Location', value = locations[math.random(#locations)] },
            { icon = 'straighten', label = 'Distance', value = math.random(2, 9) .. ' km' },
        },
    }
    return task, pay
end

-- Offer a task shortly after the player clocks in or finishes one.
local function offerTask(source)
    SetTimeout(Config.task.offerDelay * 1000, function()
        local state = working[source]
        if not state or state.phase ~= 'waiting' then return end
        state.task, state.pay = buildTask()
        state.phase = 'available'
        setPanel(source, { dispatchState = 'available', activeTask = state.task })
    end)
end

local function finishTask(source)
    local state = working[source]
    if not state or state.phase ~= 'active' then return end

    local citizenid = state.citizenid
    local pay = state.pay
    local xp = math.random(Config.task.xpMin, Config.task.xpMax)
    local rep = math.random(Config.task.repMin, Config.task.repMax)

    -- pay the player; the tablet only tracks stats, it never hands out money
    exports.qbx_core:AddMoney(source, 'cash', pay, 'demojob')

    local record = getProgress(source)
    record.tasks = record.tasks + 1
    record.earned = record.earned + pay
    addXp(record, xp)

    -- tell the tablet what happened
    exports[TABLET]:AddEarnings(citizenid, pay)
    exports[TABLET]:AddReputation(citizenid, rep)
    exports[TABLET]:AddRecentActivity(citizenid, 'Completed a job', Config.tablet.icon, Config.tablet.color)
    exports[TABLET]:AddTaskHistory(citizenid, {
        jobId = JOB_ID, jobName = Config.tablet.name, jobIcon = Config.tablet.icon, jobColor = Config.tablet.color,
        title = 'Service Call',
        breakdown = { label = 'Earnings', base = { { label = 'Pay', value = money(pay) } }, totalLabel = 'Total', total = money(pay) },
        bonuses = {},
        totalEarned = money(pay),
        totalXp = '+' .. xp .. ' XP',
    })
    exports[TABLET]:IncrementAchievement(citizenid, 'demojob_first', 1)
    exports[TABLET]:IncrementAchievement(citizenid, 'demojob_tasks', 1)
    exports[TABLET]:TrackTournamentProgress(source, JOB_ID, 1)

    state.phase = 'waiting'
    state.task, state.pay = nil, nil
    setPanel(source, { dispatchState = 'completed', activeTask = { lastPay = money(pay) } })
    offerTask(source)
end

-- The tablet calls these on us -----------------------------------------------

exports('ClockIn', function(source)
    if working[source] then return { success = false, error = 'already_clocked_in' } end
    -- a real job would check the player has a work vehicle here
    working[source] = { citizenid = getCitizenId(source), phase = 'waiting' }
    offerTask(source)
    return { success = true }
end)

exports('ClockOut', function(source)
    working[source] = nil
    -- push idle so the panel resets even if a task was offered the moment we clocked out
    setPanel(source, { dispatchState = 'idle' })
    return { success = true }
end)

exports('AcceptTask', function(source)
    local state = working[source]
    if not state or state.phase ~= 'available' then return { success = false, error = 'no_task' } end

    state.phase = 'active'
    state.startedAt = os.time()
    setPanel(source, { dispatchState = 'active', activeTask = state.task, step = 1, elapsedSeconds = 0 })

    -- demo: finish after a few seconds. a real job finishes when the work is actually done.
    local task = state.task
    SetTimeout(Config.task.duration * 1000, function()
        -- still the same task? (the player may have cancelled and taken another)
        if working[source] and working[source].task == task then
            finishTask(source)
        end
    end)

    -- the tablet forwards this to our client so it can start the on-screen work
    return { success = true, clientExport = { resource = GetCurrentResourceName(), name = 'OnTaskAccepted', data = {} } }
end)

exports('RejectTask', function(source)
    local state = working[source]
    if not state or state.phase ~= 'available' then return { success = false, error = 'no_task' } end
    state.phase = 'waiting'
    state.task, state.pay = nil, nil
    setPanel(source, { dispatchState = 'waiting' })
    offerTask(source)
    return { success = true }
end)

exports('CancelTask', function(source)
    local state = working[source]
    if not state or state.phase ~= 'active' then return { success = false, error = 'no_task' } end
    state.phase = 'waiting'
    state.task, state.pay = nil, nil
    setPanel(source, { dispatchState = 'waiting' })
    offerTask(source)
    return { success = true }
end)

exports('GetJobState', function(source)
    local state = working[source]
    if not state then return { dispatchState = 'idle', hasVehicle = true } end
    return {
        dispatchState = state.phase,
        hasVehicle = true,
        activeTask = state.task,
        step = state.phase == 'active' and 1 or nil,
        elapsedSeconds = state.phase == 'active' and state.startedAt and (os.time() - state.startedAt) or nil,
    }
end)

exports('GetJobDataForPlayer', function(source)
    local record = getProgress(source)
    local state = working[source]
    local level = Config.levels[record.level]
    return {
        level = record.level,
        maxLevel = MAX_LEVEL,
        title = level.title,
        subtitle = state and 'On duty' or 'Clock in to start working',
        xp = record.xp,
        maxXp = level.maxXp,
        currentPerks = level.perks,
        nextPerks = record.level < MAX_LEVEL and Config.levels[record.level + 1].perks or {},
        stats = {
            { label = 'Jobs Done', value = record.tasks },
            { label = 'Earned',    value = money(record.earned) },
        },
        hasVehicle = true, -- this job needs no vehicle; true keeps the Clock In button showing
        clockedIn = state ~= nil,
        dispatchState = state and state.phase or 'idle',
        activeTask = state and state.task or nil,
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

-- The tablet handles disconnects and calls this so we can clean up.
exports('OnPlayerDropped', function(source)
    working[source] = nil
end)

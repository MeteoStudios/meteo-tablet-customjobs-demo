-- meteo-jobservice-group-demo
-- The solo demo plus group support. The tablet already handles most of the group work:
-- only the leader can clock in and accept, and when we update the leader's panel the
-- tablet copies that state to every member. We only add: lock the group while a task
-- runs, pay all members when it finishes, and unlock it. See README.md.

local TABLET = Rename.prefix .. 'jobtablet'
local JOB_ID = Config.tablet.id
local MAX_LEVEL = #Config.levels

local working = {}   -- players on the clock. phase: 'waiting' | 'available' | 'active'
local progress = {}  -- saved per player in a real job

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

-- Update the dispatch panel.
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
        title = 'Crew Job',
        payment = money(pay),
        steps = { 'Drive', 'Work', 'Done' },
        details = {
            { icon = 'place',      label = 'Location', value = locations[math.random(#locations)] },
            { icon = 'straighten', label = 'Distance', value = math.random(2, 9) .. ' km' },
        },
    }
    return task, pay
end

local function offerTask(source)
    SetTimeout(Config.task.offerDelay * 1000, function()
        local state = working[source]
        if not state or state.phase ~= 'waiting' then return end
        state.task, state.pay = buildTask()
        state.phase = 'available'
        setPanel(source, { dispatchState = 'available', activeTask = state.task })
    end)
end

-- Pay one player and report it to the tablet. Used for the leader and each member.
-- Offline players (e.g. a member who left) are skipped.
local function reward(source, amount, xp, rep)
    local citizenid = getCitizenId(source)
    if not citizenid then return end

    exports.qbx_core:AddMoney(source, 'cash', amount, 'demogroupjob')

    local record = getProgress(source)
    record.tasks = record.tasks + 1
    record.earned = record.earned + amount
    addXp(record, xp)

    exports[TABLET]:AddEarnings(citizenid, amount)
    exports[TABLET]:AddReputation(citizenid, rep)
    exports[TABLET]:AddRecentActivity(citizenid, 'Completed a crew job', Config.tablet.icon, Config.tablet.color)
    exports[TABLET]:AddTaskHistory(citizenid, {
        jobId = JOB_ID, jobName = Config.tablet.name, jobIcon = Config.tablet.icon, jobColor = Config.tablet.color,
        title = 'Crew Job',
        breakdown = { label = 'Earnings', base = { { label = 'Pay', value = money(amount) } }, totalLabel = 'Total', total = money(amount) },
        bonuses = {},
        totalEarned = money(amount),
        totalXp = '+' .. xp .. ' XP',
    })
    exports[TABLET]:IncrementAchievement(citizenid, 'demogroupjob_first', 1)
    exports[TABLET]:IncrementAchievement(citizenid, 'demogroupjob_crew', 1)
    exports[TABLET]:TrackTournamentProgress(source, JOB_ID, 1)
end

local function finishTask(source)
    local state = working[source]
    if not state or state.phase ~= 'active' then return end

    local pay = state.pay
    local xp = math.random(Config.task.xpMin, Config.task.xpMax)
    local rep = math.random(Config.task.repMin, Config.task.repMax)

    reward(source, pay, xp, rep) -- the leader (or a solo player)

    -- pay each crew member their share, then unlock the group
    if state.group then
        local share = math.floor(pay * Config.memberRewardPercent)
        for _, member in ipairs(state.group.members) do
            if member.source ~= source then
                reward(member.source, share, xp, rep)
            end
        end
        exports[TABLET]:ClearGroupTask(state.group.id)
    end

    state.phase = 'waiting'
    state.task, state.pay, state.group = nil, nil, nil
    setPanel(source, { dispatchState = 'completed', activeTask = { lastPay = money(pay) } })
    offerTask(source)
end

-- The tablet calls these on us -----------------------------------------------

exports('ClockIn', function(source)
    if working[source] then return { success = false, error = 'already_clocked_in' } end
    -- only a leader or a solo player reaches here - the tablet blocks members
    working[source] = { citizenid = getCitizenId(source), phase = 'waiting' }
    offerTask(source)
    return { success = true }
end)

exports('ClockOut', function(source)
    working[source] = nil
    setPanel(source, { dispatchState = 'idle' })
    return { success = true }
end)

exports('AcceptTask', function(source)
    local state = working[source]
    if not state or state.phase ~= 'available' then return { success = false, error = 'no_task' } end

    state.phase = 'active'
    state.startedAt = os.time()

    -- if we're a group leader, lock the crew and tell each member to start
    if exports[TABLET]:IsPlayerGroupLeader(source) then
        state.group = exports[TABLET]:GetPlayerGroup(source)
        exports[TABLET]:SetGroupBusy(state.group.id, true, JOB_ID)
        for _, member in ipairs(state.group.members) do
            if member.source ~= source then
                TriggerClientEvent('meteo-jobservice-group-demo:client:startWork', member.source)
            end
        end
    end

    setPanel(source, { dispatchState = 'active', activeTask = state.task, step = 1, elapsedSeconds = 0 })

    local task = state.task
    SetTimeout(Config.task.duration * 1000, function()
        if working[source] and working[source].task == task then
            finishTask(source)
        end
    end)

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

    if state.group then
        exports[TABLET]:ClearGroupTask(state.group.id)
        for _, member in ipairs(state.group.members) do
            if member.source ~= source then
                TriggerClientEvent('meteo-jobservice-group-demo:client:stopWork', member.source)
            end
        end
    end

    state.phase = 'waiting'
    state.task, state.pay, state.group = nil, nil, nil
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

-- The leader disconnected. Unlock the crew and clear their state.
exports('OnPlayerDropped', function(source)
    local state = working[source]
    if state and state.group then
        exports[TABLET]:ClearGroupTask(state.group.id)
    end
    working[source] = nil
end)

-- A crew member disconnected. The tablet resets their panel; the leader's task keeps
-- going and reward() simply skips anyone who has left. Nothing to do here.
exports('OnMemberDropped', function(source) end)

-- The leader clocked out. The tablet already reset this member's panel. Nothing to do.
exports('OnMemberClockOut', function(source) end)

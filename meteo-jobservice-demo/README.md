# meteo-jobservice-demo

A simple **solo dispatch job** for **meteo-jobtablet** (like Taxi or Repo).

Copy this folder to make your own job (delivery, towing, courier...). The gameplay here is
fake - a task is just a timer that finishes by itself - so you can see the whole loop:
**clock in → get a task → accept → do it → get paid → repeat.**

The tablet does the hard parts for you: the app, the buttons, the leaderboards, the
achievements, the task history and the tournaments. Your job only adds a few functions.

The three demos:
- **meteo-jobservice-demo** - solo dispatch (this one)
- **meteo-jobservice-group-demo** - dispatch a group can do together
- **meteo-jobservice-simple-demo** - no dispatch (`clockIn = false`, like Fishing)

## 1. Tell the tablet about the job

In `shared/config.lua`:

```lua
Config.tablet = {
    id = 'demojob',         -- unique id for your job
    name = 'Demo Job',
    icon = 'construction',  -- icon name from fonts.google.com/icons
    color = '#F5A623',
    clockIn = true,         -- has a clock in / accept task loop
    groupSupported = false, -- solo only
    tournaments = { enabled = true, metricLabel = 'jobs' },
}
```

`server/sv_register.lua` sends this to the tablet on start. It uses
`GetCurrentResourceName()`, so it keeps working even if you rename the folder. Copy that
file as-is.

## 2. The functions the tablet calls on your job

You add these with `exports('Name', function ... end)` in `server/sv_main.lua`:

| Function | What it does |
|---|---|
| `ClockIn(source)` | Player starts work. Return `{ success = true }`. |
| `ClockOut(source)` | Player stops work. |
| `AcceptTask(source)` | Player takes the offered task. |
| `RejectTask(source)` | Player skips the task and gets a new one. |
| `CancelTask(source)` | Player stops a task they were doing. |
| `GetJobState(source)` | The player's current task state. |
| `GetJobDataForPlayer(source)` | Level, xp, perks and stats for the app. |
| `GetAchievements()` | Your achievements (added to the tablet). |
| `GetRankings(citizenid)` | Your leaderboard. |
| `OnPlayerDropped(source)` | Player left - clean up. The tablet calls this for you. |
| `SetLevel(source, level)` | Used by the `/setcivlevel` test command. |

If something is wrong, return `{ success = false, error = 'some_reason' }`.

## 3. The functions your job calls on the tablet

When a task is done, tell the tablet so it updates the stats:

```lua
local tablet = exports['meteo-jobtablet']
tablet:AddEarnings(citizenid, pay)        -- adds to total earned + jobs done
tablet:AddReputation(citizenid, rep)      -- reputation (sets the rank)
tablet:AddRecentActivity(citizenid, text, icon, color)
tablet:AddTaskHistory(citizenid, entry)   -- a line in Task History
tablet:IncrementAchievement(citizenid, id, 1)
tablet:TrackTournamentProgress(source, jobId, 1)
```

You pay the player yourself with `exports.qbx_core:AddMoney(...)`. The tablet never gives
money - it only keeps the numbers.

## 4. The dispatch panel

You move the panel by calling `UpdateDispatchState(source, jobId, { dispatchState = ... })`.
The states are:

- `idle` - not clocked in
- `waiting` - clocked in, looking for a task
- `available` - a task is offered (Accept / Reject buttons)
- `active` - doing the task
- `completed` - done, shows the pay

### Does your job need a vehicle?

The Clock In button only shows when you send `hasVehicle = true`. This demo job needs no
vehicle, so it always sends `true`. If your job needs a work vehicle, send `true` only when
the player has it - the tablet then shows "go get a vehicle from dispatch" until they do.
Send `hasVehicle` on every panel update (the demo does this in `setPanel`), not just once.

A task that is offered or active looks like this (all of it is shown by the tablet):

```lua
{
    title = 'Service Call',
    payment = '$250',
    steps = { 'Drive', 'Work', 'Done' },
    details = {
        { icon = 'place', label = 'Location', value = 'Vinewood' },
    },
}
```

## Running client-side gameplay

When the player accepts, the tablet can call a function on their game. Return a
`clientExport` from `AcceptTask`:

```lua
return { success = true, clientExport = { resource = GetCurrentResourceName(), name = 'OnTaskAccepted', data = {} } }
```

The tablet then calls `exports[...]:OnTaskAccepted(data)` on that player. That is where you
set a GPS, draw a blip, or spawn a car. See `client/cl_main.lua`.

## Install

Add `meteo-jobservice-demo` after `meteo-jobtablet` and `ensure` it. Open the tablet - the
**Demo Job** app is there. Clock in, accept the task, wait a few seconds for it to finish.
With `Config.debug = true` you see prints in the console.

## Saving data

The demo keeps level and xp in memory, so they reset when the server restarts. The demo
has no database table. A real job should make its own table and save player data there,
for example:

```sql
CREATE TABLE IF NOT EXISTS `meteo_demojob` (
    `citizenid` varchar(50) NOT NULL,
    `level` int NOT NULL DEFAULT 1,
    `xp` int NOT NULL DEFAULT 0,
    PRIMARY KEY (`citizenid`)
);
```

The tablet does not save your job's level or xp - only your own table does.


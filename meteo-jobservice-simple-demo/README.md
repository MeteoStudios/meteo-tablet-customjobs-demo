# meteo-jobservice-simple-demo

A **no-dispatch job** for meteo-jobtablet (like Fishing).

No clock in, no tasks, no dispatch panel. The app just shows level, stats, achievements and
the leaderboard. You report work to the tablet when the player does something. This is the
smallest kind of job.

## What makes it no-dispatch

One line in `shared/config.lua`:

```lua
Config.tablet = {
    ...
    clockIn = false, -- no clock in, no dispatch panel
}
```

## The functions the tablet calls

A no-dispatch job only needs three (plus `SetLevel` for the test command):

| Function | What it does |
|---|---|
| `GetJobDataForPlayer(source)` | Level, xp, perks and stats for the app. |
| `GetAchievements()` | Your achievements. |
| `GetRankings(citizenid)` | Your leaderboard. |

It does NOT need `ClockIn`, `AcceptTask`, the group functions, or `UpdateDispatchState`.
Those are only for dispatch jobs.

## Reporting work

There is no task loop, so you tell the tablet the moment work happens. Here a
`/demosimplework` command stands in for real gameplay (a fishing catch, a harvest...):

```lua
exports['meteo-jobtablet']:AddEarnings(citizenid, pay)
exports['meteo-jobtablet']:AddReputation(citizenid, rep)
exports['meteo-jobtablet']:AddTaskHistory(citizenid, entry)
exports['meteo-jobtablet']:IncrementAchievement(citizenid, id, 1)
exports['meteo-jobtablet']:TrackTournamentProgress(source, jobId, 1)
```

You pay the player yourself with `exports.qbx_core:AddMoney(...)`. In a real job you call
this from a target, a ped or a minigame instead of a command.

## Saving data

The demo uses memory and has no table. A real job makes its own table (for example
`meteo_demosimplejob`) and saves player data there.

## Install

Add `meteo-jobservice-simple-demo` after `meteo-jobtablet`. Open the tablet - the **Demo
Simple Job** app is there with no dispatch panel. Run `/demosimplework` a few times and
watch the stats, history and leaderboard change.

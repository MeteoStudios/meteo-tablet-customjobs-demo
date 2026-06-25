# meteo-jobservice-group-demo

A **dispatch job a group can do together** for meteo-jobtablet (like Cleaning or Go Postal).

This is the solo demo (`meteo-jobservice-demo`) plus group support. Read that one first -
this page only explains what changes for groups.

## What turns on groups

One line in `shared/config.lua`:

```lua
Config.tablet = {
    ...
    groupSupported = true, -- a group can do this job
}
```

With this on, the tablet lets a group leader clock in and run the job for the whole crew.

## What the tablet already does for you

You do NOT write any of this:
- Only the group **leader** can clock in and accept. Members can't.
- It checks every member is ready and not busy with another job.
- When you update the leader's panel, the tablet copies the same panel to every member.
- When the leader clocks out or leaves, it resets the members and calls your cleanup.

## What this job adds

Only a few things (see `server/sv_main.lua`):

1. When a leader accepts a task, lock the crew:
   ```lua
   if exports['meteo-jobtablet']:IsPlayerGroupLeader(source) then
       local group = exports['meteo-jobtablet']:GetPlayerGroup(source)
       exports['meteo-jobtablet']:SetGroupBusy(group.id, true, 'demogroupjob')
   end
   ```
2. When the task is done, pay every member, then unlock the crew with `ClearGroupTask(group.id)`.
3. Only the leader gets a `clientExport`, so the server sends each member a normal event to
   start their on-screen work.

## Extra functions for group jobs

A group job must also add these two. Here they are empty because the tablet does the work:

| Function | When |
|---|---|
| `OnMemberDropped(source)` | A member (not the leader) left. |
| `OnMemberClockOut(source)` | The leader clocked out, so this member is reset. |

## Saving data

Same as the solo demo: it uses memory and has no table. A real job makes its own table
(for example `meteo_demogroupjob`) and saves player data there.

## Install

Add `meteo-jobservice-group-demo` after `meteo-jobtablet`. Make a group in the tablet, set
members ready, then the leader clocks in and accepts. Everyone's panel moves together and
everyone gets paid.

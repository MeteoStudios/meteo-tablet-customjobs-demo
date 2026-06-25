# jobtablet demo

Example jobs for **meteo-jobtablet**. Copy one to make your own job. The tablet shows the
UI and keeps the stats. Your job only does the gameplay and pays the player.

| Folder | Type | Copy this when your job... |
|---|---|---|
| meteo-jobservice-demo | solo dispatch | has a "clock in, accept task" loop, played alone (like Taxi). **Start here.** |
| meteo-jobservice-group-demo | group dispatch | is the same but a group can do it together (like Cleaning). |
| meteo-jobservice-simple-demo | no dispatch | has no clock in - you just report work when it happens (like Fishing). |

### Preview Images

![Preview 1](https://r2.fivemanage.com/ND1ABtrhOCiEbMgp1LFCW/updates/update_meteo-jobtablet_02.png)
![Preview 2](https://r2.fivemanage.com/ND1ABtrhOCiEbMgp1LFCW/updates/update_meteo-jobtablet_01.png)
![Preview 3](https://r2.fivemanage.com/ND1ABtrhOCiEbMgp1LFCW/updates/update_meteo-jobtablet_03.png)

## How a job works

1. The job sets a `Config.tablet` block in `shared/config.lua` (its name, icon, color...).
2. `server/sv_register.lua` tells the tablet about the job when the server starts.
3. The job runs the gameplay and calls the tablet to give money, xp and achievements.

Read `meteo-jobservice-demo/README.md` first. The other two only explain what they add.

## Install

Put a demo after `meteo-jobtablet` and `ensure` it. The gameplay is fake (timers and a
command) so you can see how everything works without building anything.

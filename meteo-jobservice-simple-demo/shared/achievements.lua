-- The tablet merges these into its Achievements app when the job registers.
-- category must match the job id. reward is paid as reputation when collected.

Config.achievements = {
    ['demosimplejob_first'] = {
        name = 'First Harvest',
        description = 'Do your first bit of work',
        icon = 'agriculture',
        rarity = 'common',
        category = 'demosimplejob',
        target = 1,
        reward = 75,
    },
    ['demosimplejob_busy'] = {
        name = 'Green Thumb',
        description = 'Work 50 times',
        icon = 'yard',
        rarity = 'rare',
        category = 'demosimplejob',
        target = 50,
        reward = 400,
    },
}

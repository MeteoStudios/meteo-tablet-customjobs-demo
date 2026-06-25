-- The tablet merges these into its Achievements app when the job registers.
-- category must match the job id. reward is paid as reputation when collected.
Config.achievements = {
    ['demojob_first'] = {
        name = 'First Job',
        description = 'Complete your first task',
        icon = 'construction',
        rarity = 'common',
        category = 'demojob',
        target = 1,
        reward = 100,
    },
    ['demojob_tasks'] = {
        name = 'Hard Worker',
        description = 'Complete 25 tasks',
        icon = 'engineering',
        rarity = 'rare',
        category = 'demojob',
        target = 25,
        reward = 500,
    },
}

-- The tablet merges these into its Achievements app when the job registers.
-- category must match the job id. reward is paid as reputation when collected.

Config.achievements = {
    ['demogroupjob_first'] = {
        name = 'Group Effort',
        description = 'Complete your first group job task',
        icon = 'groups',
        rarity = 'common',
        category = 'demogroupjob',
        target = 1,
        reward = 100,
    },
    ['demogroupjob_crew'] = {
        name = 'Full Crew',
        description = 'Complete 20 group job tasks',
        icon = 'diversity_3',
        rarity = 'rare',
        category = 'demogroupjob',
        target = 20,
        reward = 600,
    },
}

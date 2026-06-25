fx_version 'cerulean'
game 'gta5'

name 'meteo-jobservice-simple-demo'
description 'Reference / template NON-DISPATCH job (clockIn=false) for the meteo-jobtablet'
author 'Meteo Studios'
version '1.0.0'

-- ox_lib 'locale'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/rename.lua',
    'shared/config.lua',
    'shared/achievements.lua',
    'shared/utils.lua',
}

server_scripts {
    'server/sv_main.lua',
    'server/sv_register.lua',
}

lua54 'yes'

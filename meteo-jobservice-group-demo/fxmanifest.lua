fx_version 'cerulean'
game 'gta5'

name 'meteo-jobservice-group-demo'
description 'Reference / template DISPATCH job WITH group support for the meteo-jobtablet'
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

client_scripts {
    'client/cl_main.lua',
}

server_scripts {
    'server/sv_main.lua',
    'server/sv_register.lua',
}

lua54 'yes'

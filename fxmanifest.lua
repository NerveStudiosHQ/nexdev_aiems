fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'nex_aiems'
author 'nex.dev | 6disr'
description 'AI EMS Advanced'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'bridge/loader.lua',
    'shared/*.lua'
}

client_scripts {
    'bridge/client/*.lua',
    'client/*.lua'
}

server_scripts {
    'bridge/server/*.lua',
    'server/main.lua'
}

files {
    'locales/*.json'
}

dependencies {
    'ox_lib'
}
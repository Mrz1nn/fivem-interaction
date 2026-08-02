fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fivem-interaction-kit'
author 'fivem-interaction-kit'
description 'Standalone map interaction points with blips, markers, optional NPCs and a NUI panel.'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/script.js'
}

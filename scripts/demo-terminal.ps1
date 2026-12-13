# Abre 4 paneles en Windows Terminal: servidor, bot, suscriptor y consola libre
$root = Split-Path -Parent $PSScriptRoot
wt -d $root powershell -NoExit -File scripts\start-server.ps1 `; `
   split-pane -V -d $root powershell -NoExit -File scripts\start-bot.ps1 `; `
   split-pane -H -d $root powershell -NoExit -Command "nats sub 'chat.>'" `; `
   move-focus left `; split-pane -H -d $root powershell -NoExit

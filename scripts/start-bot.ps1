$root = Split-Path -Parent $PSScriptRoot
Set-Location (Join-Path $root "bot")
if (-not (Test-Path node_modules)) { npm install }
node bot.mjs

# Arranca el servidor NATS con la config del repo.
# Busca nats-server en el PATH o en .\bin\nats-server.exe
$root = Split-Path -Parent $PSScriptRoot
$exe = (Get-Command nats-server -ErrorAction SilentlyContinue).Source
if (-not $exe) { $exe = Join-Path $root "bin\nats-server.exe" }
if (-not (Test-Path $exe)) {
  Write-Host "No encuentro nats-server. Ponlo en el PATH o en .\bin\" -ForegroundColor Red
  exit 1
}
& $exe -c (Join-Path $root "server\nats-server.conf")

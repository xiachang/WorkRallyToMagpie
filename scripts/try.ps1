# Load this plugin into a throw-away magpie: a separate HOME means the real
# magpie, its plugins and its sign-ins are never touched.
#
#   pwsh -File scripts/try.ps1
#   pwsh -File scripts/try.ps1 -Login        # also sign in through the browser
#
# magpie must be on PATH, or set $env:MAGPIE to the executable.

param(
  [string]$Magpie = $env:MAGPIE,
  [switch]$Login,
  [int]$Port = 3499
)

$ErrorActionPreference = "Stop"
$pluginDir = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if (-not $Magpie) {
  $cmd = Get-Command magpie -ErrorAction SilentlyContinue
  if ($cmd) { $Magpie = $cmd.Source } else { throw "magpie not found; set -Magpie <path to magpie.exe> or `$env:MAGPIE" }
}

$sandbox = Join-Path ([System.IO.Path]::GetTempPath()) ("magpie-sandbox-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $sandbox | Out-Null
New-Item -ItemType Directory -Path (Join-Path $sandbox ".config") | Out-Null
New-Item -ItemType Directory -Path (Join-Path $sandbox ".cache") | Out-Null

$env:HOME = $sandbox
$env:XDG_CONFIG_HOME = Join-Path $sandbox ".config"
$env:XDG_CACHE_HOME = Join-Path $sandbox ".cache"
$env:MAGPIE_ADDR = "127.0.0.1:$Port"

function Invoke-Magpie {
  param([string[]]$Arguments)
  & $Magpie @Arguments
}

Write-Host "sandbox: $sandbox" -ForegroundColor Cyan
Write-Host "`n== plugin add" -ForegroundColor Green
Invoke-Magpie @("plugin", "add", $pluginDir)
Write-Host "`n== plugin --json" -ForegroundColor Green
Invoke-Magpie @("plugin", "--json")

if ($Login) {
  Write-Host "`n== plugin login workrally (a browser window will open)" -ForegroundColor Green
  Invoke-Magpie @("plugin", "login", "workrally")
}

Write-Host "`n== provider test workrally" -ForegroundColor Green
Invoke-Magpie @("provider", "test", "workrally")
Write-Host "`n== quota" -ForegroundColor Green
Invoke-Magpie @("quota")

Write-Host "`nThe sandbox is kept at $sandbox so you can inspect plugin-auth.json." -ForegroundColor Yellow
Write-Host "Delete it when you are done." -ForegroundColor Yellow
# LAB1095 Agents: installs the Rakazo desktop app on Windows and points it at our server.
#   irm https://agents.lab1095.dev/guide/install-windows.ps1 | iex
# Safe to run again:
#   1. Writes %APPDATA%\Rakazo\setup.json FIRST, so the first launch (the installer may start the app when it
#      finishes) already opens our server instead of Rakazo Cloud. It never replaces a setup.json that points
#      elsewhere unless $env:RAKAZO_OVERWRITE = "1" (backup kept), and never touches it while the app is running.
#   2. Downloads the latest Rakazo Setup .exe and runs it (skipped if already installed).
#   3. Opens the app. The Google login is yours.
# Everything runs inside & { ... } so the preferences below do not leak into your PowerShell session.
& {
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"  # the progress bar makes Invoke-WebRequest very slow in PowerShell 5.1
$Server = "https://agents.lab1095.dev"
$Url = "https://rakazo.com/api/download?platform=windows"
$ConfDir = Join-Path $env:APPDATA "Rakazo"
$Setup = Join-Path $ConfDir "setup.json"
$Exe = Join-Path $env:LOCALAPPDATA "Programs\Rakazo\Rakazo.exe"

function Write-Setup {
  New-Item -ItemType Directory -Force -Path $ConfDir | Out-Null
  $json = "{`n  `"mode`": `"existing`",`n  `"serverUrl`": `"$Server`"`n}`n"
  # UTF-8 without BOM: the app cannot read a file that starts with a BOM.
  [System.IO.File]::WriteAllText($Setup, $json, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-ServerUrl { try { ((Get-Content $Setup -Raw | ConvertFrom-Json).serverUrl) -replace '/$','' } catch { '' } }

$running = [bool](Get-Process -Name Rakazo -ErrorAction SilentlyContinue)
if ($running) {
  Write-Host "O Rakazo esta aberto, entao nao mexi na escolha de servidor. Feche o app e rode este script de novo."
} elseif (-not (Test-Path $Setup)) {
  Write-Setup; Write-Host "Servidor pre-configurado: $Server"
} elseif ((Get-ServerUrl) -eq $Server) {
  Write-Host "O servidor ja estava configurado: $Server"
} elseif ($env:RAKAZO_OVERWRITE -eq "1") {
  Copy-Item $Setup "$Setup.bak.$(Get-Date -Format yyyyMMddHHmmss)"; Write-Setup
  Write-Host "Servidor trocado para $Server (copia da configuracao antiga guardada ao lado)."
} else {
  Write-Host "Ja existe uma configuracao de servidor diferente em $Setup. Nao alterei."
  Write-Host "Para usar o nosso: no Rakazo, menu 'Change Rakazo Server...', ou rode de novo com RAKAZO_OVERWRITE=1."
}

if (-not (Test-Path $Exe)) {
  $Installer = Join-Path $env:TEMP "Rakazo-Setup.exe"
  Write-Host "Baixando o Rakazo (alguns minutos)..."
  Invoke-WebRequest -Uri $Url -OutFile $Installer -UseBasicParsing
  Write-Host "Instalando (sem janelas)..."
  Start-Process -FilePath $Installer -ArgumentList "/S" -Wait
  Remove-Item $Installer -ErrorAction SilentlyContinue
} else {
  Write-Host "Rakazo ja esta instalado. Mantendo (o app se atualiza sozinho)."
}

if (Test-Path $Exe) { if (-not (Get-Process -Name Rakazo -ErrorAction SilentlyContinue)) { Start-Process $Exe } }
else { Write-Host "Abra o Rakazo pelo menu Iniciar." }
Write-Host "Pronto! Entre com o Google (@lab1095.com.br). Se aparecer o Rakazo Cloud, clique em 'Change server' no rodape e use $Server"
}

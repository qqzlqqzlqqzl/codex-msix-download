param(
  [string]$InstallDir = "$env:LOCALAPPDATA\Programs\OpenAI\Codex",
  [switch]$DesktopShortcut,
  [switch]$AddToPath
)

$ErrorActionPreference = "Stop"

$PackageName = "OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0"
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$PayloadDir = Join-Path $ScriptRoot "payload\$PackageName"
$AppExe = Join-Path $PayloadDir "app\Codex.exe"

if (-not (Test-Path -LiteralPath $AppExe)) {
  throw "Payload is incomplete. Missing: $AppExe"
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

$robocopy = Get-Command robocopy.exe -ErrorAction Stop
& $robocopy.Source $PayloadDir $InstallDir /E /COPY:DAT /R:2 /W:1 /NFL /NDL /NP | Out-Host
if ($LASTEXITCODE -gt 7) {
  throw "robocopy failed with exit code $LASTEXITCODE"
}

$InstalledExe = Join-Path $InstallDir "app\Codex.exe"
$StartMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$ShortcutPath = Join-Path $StartMenuDir "Codex.lnk"
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($ShortcutPath)
$shortcut.TargetPath = $InstalledExe
$shortcut.WorkingDirectory = Split-Path -Parent $InstalledExe
$shortcut.IconLocation = "$InstalledExe,0"
$shortcut.Save()

if ($DesktopShortcut) {
  $DesktopPath = [Environment]::GetFolderPath("Desktop")
  $DesktopLnk = Join-Path $DesktopPath "Codex.lnk"
  $desktopShortcutObject = $shell.CreateShortcut($DesktopLnk)
  $desktopShortcutObject.TargetPath = $InstalledExe
  $desktopShortcutObject.WorkingDirectory = Split-Path -Parent $InstalledExe
  $desktopShortcutObject.IconLocation = "$InstalledExe,0"
  $desktopShortcutObject.Save()
}

if ($AddToPath) {
  $CliDir = Join-Path $InstallDir "app\resources"
  $currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
  $entries = @($currentUserPath -split ";" | Where-Object { $_ })
  if ($entries -notcontains $CliDir) {
    $newPath = (($entries + $CliDir) -join ";")
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
  }
}

$installRecord = @{
  name = "Codex"
  package = $PackageName
  version = "26.601.2237.0"
  installDir = $InstallDir
  installedAt = (Get-Date).ToString("o")
  source = "Local WindowsApps package copy"
} | ConvertTo-Json -Depth 3

$installRecord | Set-Content -LiteralPath (Join-Path $InstallDir "codex-local-install.json") -Encoding UTF8

Write-Host "Codex installed to: $InstallDir"
Write-Host "Start menu shortcut: $ShortcutPath"
Write-Host "User data was not installed, copied, or removed."

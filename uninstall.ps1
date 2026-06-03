param(
  [string]$InstallDir = "$env:LOCALAPPDATA\Programs\OpenAI\Codex",
  [switch]$RemoveFromPath
)

$ErrorActionPreference = "Stop"

$ShortcutPath = Join-Path (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs") "Codex.lnk"
$DesktopLnk = Join-Path ([Environment]::GetFolderPath("Desktop")) "Codex.lnk"

Remove-Item -LiteralPath $ShortcutPath -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $DesktopLnk -Force -ErrorAction SilentlyContinue

if ($RemoveFromPath) {
  $CliDir = Join-Path $InstallDir "app\resources"
  $currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")
  $entries = @($currentUserPath -split ";" | Where-Object { $_ -and ($_ -ne $CliDir) })
  [Environment]::SetEnvironmentVariable("Path", ($entries -join ";"), "User")
}

$resolvedInstall = [System.IO.Path]::GetFullPath($InstallDir)
$defaultRoot = [System.IO.Path]::GetFullPath((Join-Path $env:LOCALAPPDATA "Programs\OpenAI\Codex"))

if ($resolvedInstall -eq $defaultRoot -or $resolvedInstall.EndsWith("\OpenAI\Codex")) {
  Remove-Item -LiteralPath $resolvedInstall -Recurse -Force -ErrorAction SilentlyContinue
  Write-Host "Removed Codex install directory: $resolvedInstall"
} else {
  Write-Host "Skipped removing non-standard install directory: $resolvedInstall"
}

Write-Host "User data was not removed."

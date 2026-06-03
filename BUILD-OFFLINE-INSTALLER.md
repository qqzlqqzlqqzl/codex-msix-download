# Codex Offline Installer Build Notes

These notes document how the `Codex-Offline-Installer-26.601.2237.0-x64.exe`
release asset was built, so a future maintainer or AI agent can reproduce or
update it without accidentally packaging user data.

## Goal

Create a complete Windows installer from the locally installed Codex app without
using Microsoft Store during installation on the target machine.

The release asset is a normal Inno Setup installer, not an MSIX package. It
copies the Codex application files into a per-user install directory and creates
shortcuts.

## Privacy Boundary

Only copy files from the installed application package directory:

```text
C:\Program Files\WindowsApps\OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0
```

Do not copy any of these locations:

```text
%USERPROFILE%\.codex
%APPDATA%
%LOCALAPPDATA%\OpenAI
browser profiles or caches
tokens, sessions, API keys, chat history, workspace files
```

The installed package may contain `.codex-plugin` directories under bundled
plugins. Those are application plugin metadata, not the user's `%USERPROFILE%\.codex`
configuration directory.

## Tools Used

- `robocopy.exe`, built into Windows
- Inno Setup 6, installed with:

```powershell
winget install --id JRSoftware.InnoSetup --source winget --accept-source-agreements --accept-package-agreements --silent --disable-interactivity
```

The installed compiler path in this build was:

```text
%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe
```

## Build Steps

1. Confirm the installed Codex package:

```powershell
Get-AppxPackage |
  Where-Object { $_.Name -eq 'OpenAI.Codex' } |
  Select-Object Name,PackageFullName,Version,InstallLocation
```

For this release:

```text
Name: OpenAI.Codex
PackageFullName: OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0
Version: 26.601.2237.0
InstallLocation: C:\Program Files\WindowsApps\OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0
```

2. Copy the application package into a staging directory.

The first attempt used a long path under `D:\codex-msix-download\dist\...`.
Inno Setup failed while compressing very deep Chromium DevTools paths with:

```text
The system cannot find the path specified.
```

Use a short staging path instead:

```powershell
$pkg = 'OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0'
$src = "C:\Program Files\WindowsApps\$pkg"
$shortRoot = 'D:\cx'
$shortPayload = Join-Path $shortRoot 'p'

Remove-Item -LiteralPath $shortRoot -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $shortPayload | Out-Null

Copy-Item -LiteralPath 'README-OFFLINE-INSTALLER.txt' -Destination (Join-Path $shortRoot 'README-OFFLINE-INSTALLER.txt') -Force

$manifest = [ordered]@{
  name = 'Codex Offline Installer'
  package = $pkg
  version = '26.601.2237.0'
  source = $src
  builtAt = (Get-Date).ToString('o')
  excludes = @(
    '%USERPROFILE%\.codex',
    '%APPDATA%',
    '%LOCALAPPDATA%\OpenAI',
    'browser data',
    'tokens',
    'sessions',
    'API keys'
  )
  install = 'Run the installer exe, or use /VERYSILENT for silent install'
} | ConvertTo-Json -Depth 4

$manifest | Set-Content -LiteralPath (Join-Path $shortRoot 'manifest.json') -Encoding UTF8

robocopy.exe $src $shortPayload /E /COPY:DAT /R:2 /W:1 /NFL /NDL /NP
if ($LASTEXITCODE -gt 7) { throw "robocopy failed with exit code $LASTEXITCODE" }
```

Expected payload size for this release:

```text
Files: 8772
Bytes: 1470383093
```

3. Compile the installer with Inno Setup.

The checked-in `CodexOfflineInstaller.iss` expects the short staging path:

```text
D:\cx
```

Compile:

```powershell
& "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" /Qp .\CodexOfflineInstaller.iss
```

Output:

```text
D:\codex-msix-download\dist\Codex-Offline-Installer-26.601.2237.0-x64.exe
```

For this release:

```text
Size: 343357594 bytes
SHA256: 048C8C19E78291629E1F05B77748B22B08EFDCB67B14CCF9BF8F0A4FA188A287
```

4. Create the SHA256 sidecar:

```powershell
$file = 'D:\codex-msix-download\dist\Codex-Offline-Installer-26.601.2237.0-x64.exe'
$hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
"$hash  Codex-Offline-Installer-26.601.2237.0-x64.exe" |
  Set-Content -LiteralPath "$file.sha256.txt" -Encoding ASCII
```

## Verification

Silent install into a temporary directory:

```powershell
$installer = 'D:\codex-msix-download\dist\Codex-Offline-Installer-26.601.2237.0-x64.exe'
$installDir = 'D:\cx-test\Codex'

Remove-Item -LiteralPath 'D:\cx-test' -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path 'D:\cx-test' | Out-Null

& $installer /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /NOICONS /TASKS="" /DIR="$installDir"
```

Wait for the installer process to finish, then verify:

```powershell
Test-Path -LiteralPath 'D:\cx-test\Codex\app\Codex.exe'
& 'D:\cx-test\Codex\app\resources\codex.exe' --version
```

Expected CLI output for this release:

```text
codex-cli 0.136.0-alpha.2
```

Silent uninstall:

```powershell
& 'D:\cx-test\Codex\unins000.exe' /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
```

If the directory remains immediately after uninstall, wait a few seconds before
checking again. Inno Setup may still be finishing cleanup in a child process.

## Publish to GitHub Releases

Do not commit the installer binary or `dist/` contents. Upload them as release
assets:

```powershell
gh release create codex-offline-installer-26.601.2237.0 `
  'D:\codex-msix-download\dist\Codex-Offline-Installer-26.601.2237.0-x64.exe' `
  'D:\codex-msix-download\dist\Codex-Offline-Installer-26.601.2237.0-x64.exe.sha256.txt' `
  --repo qqzlqqzlqqzl/codex-msix-download `
  --target main `
  --title 'Codex Offline Installer 26.601.2237.0' `
  --notes 'Offline installer built from the locally installed Codex application package.' `
  --latest
```

Current release:

```text
https://github.com/qqzlqqzlqqzl/codex-msix-download/releases/tag/codex-offline-installer-26.601.2237.0
```

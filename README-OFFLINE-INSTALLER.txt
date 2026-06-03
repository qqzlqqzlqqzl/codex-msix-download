Codex Offline Installer
=======================

Package: OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0
Version: 26.601.2237.0
Source: Local installed application directory:
  C:\Program Files\WindowsApps\OpenAI.Codex_26.601.2237.0_x64__2p2nqsd0c76g0

This offline package does not use Microsoft Store.

Install
-------
Extract the zip, open PowerShell in the extracted folder, then run:

  PowerShell -ExecutionPolicy Bypass -File .\install.ps1

Optional flags:

  -DesktopShortcut   Create a desktop shortcut.
  -AddToPath         Add app\resources to the current user's PATH for bundled CLI tools.
  -InstallDir PATH   Install to a custom directory.

Default install location:

  %LOCALAPPDATA%\Programs\OpenAI\Codex

Uninstall
---------
Run:

  PowerShell -ExecutionPolicy Bypass -File .\uninstall.ps1

Privacy
-------
This package was built only from the WindowsApps application directory. It does not include:

  %USERPROFILE%\.codex
  %APPDATA%
  %LOCALAPPDATA%\OpenAI
  browser data
  tokens, sessions, API keys, or chat/workspace files

Notes
-----
This is a local offline copy of the installed app, not a Microsoft Store MSIX install.
It creates a normal shortcut to app\Codex.exe.

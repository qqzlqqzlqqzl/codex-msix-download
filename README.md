# codex-msix-download

Public download repository for Codex Windows installer release assets.

## Latest Offline Installer

Download the latest offline installer from Releases:

- [Codex Offline Installer 26.601.2237.0](https://github.com/qqzlqqzlqqzl/codex-msix-download/releases/tag/codex-offline-installer-26.601.2237.0)
- Direct asset: [Codex-Offline-Installer-26.601.2237.0-x64.exe](https://github.com/qqzlqqzlqqzl/codex-msix-download/releases/download/codex-offline-installer-26.601.2237.0/Codex-Offline-Installer-26.601.2237.0-x64.exe)
- SHA256: `048C8C19E78291629E1F05B77748B22B08EFDCB67B14CCF9BF8F0A4FA188A287`

This installer is built from a locally installed Codex application package and
does not use Microsoft Store during installation on the target machine.

It does not include local Codex config, API keys, auth tokens, user sessions,
browser data, or files from `%USERPROFILE%\.codex`.

## Build Notes

See [BUILD-OFFLINE-INSTALLER.md](BUILD-OFFLINE-INSTALLER.md) for the full
reproducible build notes, including the compression approach, long-path issue,
privacy boundary, verification commands, and GitHub Release upload flow.

## Previous Store Installer

- [Codex Microsoft Store Installer 26.506.3741.0](https://github.com/qqzlqqzlqqzl/codex-msix-download/releases/tag/codex-store-installer-26.506.3741.0)
- Direct asset: [Codex.Installer.exe](https://github.com/qqzlqqzlqqzl/codex-msix-download/releases/download/codex-store-installer-26.506.3741.0/Codex.Installer.exe)
- Microsoft Store product ID: `9PLM9XGG6VKS`
- Download source: `https://get.microsoft.com/installer/download/9PLM9XGG6VKS`
- Publisher/signature: `Microsoft Corporation`
- SHA256: `2D365C101831231F5F6C01EC3BA5D2F82510B97979F07AFCE93F84046B8BF6B9`

The previous Store installer is a web installer, so the target PC needs network
access and compatible Windows Store/App Installer services.

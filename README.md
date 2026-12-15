# Shan Shui Terminal

Shan Shui (山水, “mountain and water”) brings a Chinese ink landscape, a paper-toned palette, and a custom PowerShell prompt to Windows Terminal.

<img src="src/legacy/payload/shan-shui-tinta.png" width="520" alt="Shan Shui ink landscape used by the original Windows Terminal profile">

## Install the original edition

Download `Instalar-ShanShui.exe` from the [v1.0.0 release](../../releases/tag/v1.0.0), run it on Windows, and open a new PowerShell tab in Windows Terminal.

The original installer can use WinGet to install PowerShell 7, Windows Terminal, and Oh My Posh when they are missing. It installs MesloLGM Nerd Font through Oh My Posh when needed. It configures the Windows Terminal PowerShell profile, sets it as the default, and updates the current user's PowerShell profile. The installer and its console messages are preserved in their original form.

## How it works

- `src/legacy/ShanShuiLauncher.cs` extracts an embedded ZIP into a temporary directory and runs the bootstrap script.
- `Preparar-ShanShui.ps1` locates the required apps and passes Windows Terminal settings to `Instalar-ShanShui.ps1`.
- `Instalar-ShanShui.ps1` installs the artwork and Oh My Posh config into `~/.shan-shui`. It backs up existing files under `~/.shan-shui/backups` before updating settings and its marked PowerShell profile blocks.
- The PowerShell profile sets PSReadLine colors and history predictions and starts the Oh My Posh prompt and welcome screen in Windows Terminal.

To restore your earlier configuration, copy the relevant backed-up profile and settings files to their original locations, then open a fresh terminal.

## Build from source

On 64-bit Windows with PowerShell 7 and the Windows .NET Framework 4.x compiler, run this from the repository root.

```powershell
pwsh -NoProfile -File .\Build.ps1
```

The build places `Instalar-ShanShui.exe` in `dist/`. Pass `-Verify` to build and run the installer's fixture check, or test the release binary directly.

```powershell
pwsh -NoProfile -File .\Build.ps1 -Verify
.\dist\Instalar-ShanShui.exe --verify
```

Verification creates temporary Terminal and PowerShell settings, checks the backup and installed artwork, then repeats the install to check that the resulting files stay the same.

## Release versions

`v1.0.0` is the first versioned repository snapshot and contains the original executable. The executable retains its internal assembly version, `1.2.0.0`. Build timestamps can make a freshly built executable differ from the archived binary.

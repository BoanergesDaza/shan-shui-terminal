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

## Stone and Clay preview

This development branch adds Stone and Clay, each with a paper-light and charcoal-dark palette. Windows Terminal follows the Windows app appearance setting. Its profile menu has both working profiles and a separate welcome profile that shows the original landscape. Zed follows the system setting and overrides only the terminal colors of its selected light and dark editor themes.

Oh My Posh loads from the shared PowerShell 7 profile. Other editors can use the same prompt by starting `pwsh` with its profile enabled. Configure the same ANSI palette and font in those editors for matching colors. Codex and Claude Code use the terminal's typography and indexed colors where supported. Colors that either CLI sets explicitly can still vary.

### Try the preview

Install PowerShell 7 and Oh My Posh, then run `oh-my-posh font install JetBrainsMono`. The preview uses its `JetBrainsMono NFM` family. Windows Terminal uses 15 points. Zed uses a 20-pixel setting as a starting size for a comparable display at 96 DPI.

Pass the settings paths for the Windows Terminal edition you have and for Zed if installed. This example uses the stable Microsoft Store edition of Windows Terminal.

```powershell
$terminal = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
$zed = "$env:APPDATA\Zed\settings.json"
.\Install-Preview.ps1 -Palette Stone -TerminalSettings $terminal -ZedSettings $zed
```

Use `-Palette Clay` to choose Clay as the default in both apps. Reopen terminal sessions after setup. The indexed colors follow the host palette. The PSReadLine history selection reads the system appearance when a new PowerShell session starts.

The preview records backups in `~/.shan-shui/preview/backups/`, with a `restore.txt` mapping each file to its original path. It removes the two known v1 profile blocks and enables the shared PowerShell profile. Existing JSON settings are loaded and written back, which normalizes formatting and removes JSON comments.

See the [Windows Terminal profile settings](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/profile-appearance) and [Zed theme overrides](https://zed.dev/docs/themes#theme-overrides) for the supported settings.

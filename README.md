<p align="center">
  <img src="src/legacy/payload/shan-shui-tinta.png" width="680" alt="Chinese ink landscape with mountains, a winding river, and a red seal">
</p>

<h1 align="center">山水 · Shan Shui Terminal</h1>

<p align="center">A Chinese ink landscape and a custom PowerShell prompt for Windows Terminal.</p>

<p align="center">
  <a href="#install-the-original-edition">Installer</a> ·
  <a href="#install-the-prerequisites-yourself">Manual setup</a> ·
  <a href="#how-the-prompt-works">Oh My Posh</a> ·
  <a href="#build-from-source">Build</a>
</p>

## At the prompt

Shan Shui means “mountain and water.” The original edition takes its palette from the landscape. It uses warm paper, ink-colored text, and a red dragon beside the prompt.

<p align="center">
  <img src="docs/images/original-terminal.png" width="720" alt="A PowerShell session running git status with the original Shan Shui prompt and ink landscape">
</p>

*Recorded from a PowerShell session in a sample Git repository and rendered with the original terminal palette and background.*

## Install the original edition

Download `Instalar-ShanShui.exe` from the [v1.0.0 release](../../releases/tag/v1.0.0). Run it on Windows, then open a new **PowerShell** tab in Windows Terminal. The installer can use WinGet to add PowerShell 7, Windows Terminal, and Oh My Posh if they are missing. It can also install Meslo through Oh My Posh.

The installer sets PowerShell as the default Windows Terminal profile and adds the theme to your PowerShell profile. It saves copies of existing files before updating them. The original executable retains its Spanish messages.

## Install the prerequisites yourself

If you want to build from source or set up the prompt by hand, open a Windows PowerShell or Windows Terminal window and run these commands. Skip any package you already have.

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
winget install --id Microsoft.WindowsTerminal --exact --source winget
winget install --id JanDeDobbeleer.OhMyPosh --exact --source winget
```

Close the window, open a fresh one, and enter `pwsh` to start PowerShell 7. Check both installs and add the font from the original edition.

```powershell
$PSVersionTable.PSVersion
oh-my-posh version
oh-my-posh font install Meslo
```

In Windows Terminal, open **Settings → Profiles → PowerShell → Appearance** and select the installed MesloLGM Nerd Font family. The font supplies the Git and prompt glyphs. See the official guides for other install methods. [PowerShell 7 on Windows](https://learn.microsoft.com/en-us/powershell/scripting/install/installing-powershell-on-windows) · [Oh My Posh on Windows](https://ohmyposh.dev/docs/installation/windows)

## How the prompt works

On a new Windows Terminal tab, the original PowerShell profile initializes Oh My Posh with [`shan-shui.omp.json`](src/legacy/payload/shan-shui.omp.json). The JSON uses a text segment for `龍`, a session segment for the user name, a path segment for the working directory, and a Git segment for the branch. A second block draws the input marker. PSReadLine handles command colors and history suggestions. Windows Terminal handles the landscape, base palette, and font.

To try **just the prompt**, run the following in PowerShell 7 from the repository root.

```powershell
$theme = Join-Path $HOME '.shan-shui'
New-Item -ItemType Directory -Path $theme -Force | Out-Null
Copy-Item .\src\legacy\payload\shan-shui.omp.json -Destination $theme
oh-my-posh init pwsh --config (Join-Path $theme 'shan-shui.omp.json') | Invoke-Expression
```

To load it in future sessions, put this line in the profile shown by `$PROFILE.CurrentUserAllHosts` in PowerShell 7. Add it only if your profile does not already initialize Oh My Posh. You can keep your existing profile contents.

```powershell
oh-my-posh init pwsh --config (Join-Path $HOME '.shan-shui/shan-shui.omp.json') | Invoke-Expression
```

Adjust the segments and their colors in the JSON, then open a fresh tab. [Oh My Posh configuration guide](https://ohmyposh.dev/docs/installation/customize)

## Build from source

On 64-bit Windows with PowerShell 7 and the Windows .NET Framework 4.x compiler, run this from the repository root.

```powershell
pwsh -NoProfile -File .\Build.ps1
```

The build places `Instalar-ShanShui.exe` in `dist/`. The C# launcher extracts an embedded ZIP, the bootstrap installs missing prerequisites, and the installer copies the assets and updates Windows Terminal and PowerShell.

```powershell
pwsh -NoProfile -File .\Build.ps1 -Verify
.\dist\Instalar-ShanShui.exe --verify
```

Verification creates temporary settings, checks the backup and installed artwork, and repeats the install to check that the results stay the same.

## Restore a previous setup

Look under `~/.shan-shui/backups/` for the backup created by the original installer. Copy the relevant Windows Terminal settings, PowerShell profile, or theme files back to their original locations. Open a fresh terminal tab.

## Release versions

`v1.0.0` is the first versioned repository snapshot. The archived executable retains its internal assembly version, `1.2.0.0`. A freshly built executable can have a different checksum because of build timestamps.

The [Stone and Clay preview](../../tree/feature/stone-clay#stone-and-clay-preview) adds system-aware light and dark palettes and matching Zed terminal colors.

<table>
  <tr>
    <th>Stone preview · Dark</th>
    <th>Clay preview · Dark</th>
  </tr>
  <tr>
    <td><img src="docs/images/stone-terminal.png" width="390" alt="Stone preview showing two PowerShell history suggestions"></td>
    <td><img src="docs/images/clay-terminal.png" width="390" alt="Clay preview showing two PowerShell history suggestions"></td>
  </tr>
</table>

*Recorded from PowerShell in a sample Git repository and rendered with the preview palettes.*

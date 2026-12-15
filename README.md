<p align="center">
  <img src="docs/images/shan-shui-scroll.png" width="820" alt="山水 · Shan Shui Terminal in Chinese brush calligraphy on an ink-wash landscape">
</p>

<p align="center">A Chinese ink landscape and a custom PowerShell prompt for Windows Terminal.</p>

<p align="center">
  <a href="#terminal-gallery">Gallery</a> · <a href="#zed-terminal-demo">Zed demo</a> ·
  <a href="#install-the-original-edition">Installer</a> ·
  <a href="#install-the-prerequisites-yourself">Manual setup</a> ·
  <a href="#how-the-prompt-works">Oh My Posh</a> ·
  <a href="#build-from-source">Build</a>
</p>

## Terminal gallery

<picture>
  <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset="docs/images/stone-terminal.png">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/stone-terminal-light.png">
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/terminal-demo-dark.gif">
  <img src="docs/images/terminal-demo-light.gif" width="760" alt="Animated Shan Shui terminal typing git status --short and moving through two PSReadLine history entries">
</picture>

*Recorded preview in the Stone palette. The animation plays back a sample session without running commands on your device.*

Open a panel to explore the other palettes. The Stone and Clay previews follow your device's color preference.

<details>
<summary><strong>Original · Ink landscape</strong></summary>

<img src="docs/images/original-terminal.png" width="760" alt="PowerShell running git status with the original Shan Shui dragon prompt and landscape">

The original edition uses warm paper, ink-colored text, and a red dragon beside the prompt.

</details>

<details>
<summary><strong>Stone · Gray and white</strong></summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/stone-terminal.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/stone-terminal-light.png">
  <img src="docs/images/stone-terminal-light.png" width="760" alt="PowerShell in the Stone palette with a Git branch and two PSReadLine history suggestions">
</picture>

</details>

<details>
<summary><strong>Clay · Terracotta</strong></summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/clay-terminal.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/clay-terminal-light.png">
  <img src="docs/images/clay-terminal-light.png" width="760" alt="PowerShell in the Clay palette with a Git branch and two PSReadLine history suggestions">
</picture>

</details>

*Recorded from PowerShell in a sample Git repository. The panels show captured terminal output.*

## Zed terminal demo

<picture>
  <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset="docs/images/zed-agents-dark.png">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/zed-agents-light.png">
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/zed-agents-dark.gif">
  <img src="docs/images/zed-agents-light.gif" width="820" alt="Animated mockup of Zed with Codex and Claude Code in two integrated terminal panes using the Stone palette">
</picture>

[Light preview](docs/images/zed-agents-light.gif) · [Dark preview](docs/images/zed-agents-dark.gif)

*An animated illustration of Codex and Claude Code in Zed using the Stone palette. The prompts and responses are scripted for the demo, so viewing it runs neither tool.*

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

Shan Shui uses `MAJOR.MINOR.PATCH` with optional pre-release labels.

- `1.0.1` is a compatible fix.
- `1.1.0` adds compatible features such as new palettes or editor integration.
- `2.0.0` is for changes that break existing setup or upgrade workflows.

Use `-alpha.1` for early experiments, `-beta.1` for wider testing, and `-rc.1` for a release candidate. A stable release drops the suffix. Increment the pre-release counter when publishing a new build of the same stage.

The [v1.0.0 release](https://github.com/BoanergesDaza/shan-shui-terminal/releases/tag/v1.0.0) is the archived original and retains its executable's internal version, `1.2.0.0`. Try the [v1.1.0-beta.2 pre-release](https://github.com/BoanergesDaza/shan-shui-terminal/releases/tag/v1.1.0-beta.2) for the updated welcome screen, Stone and Clay palettes, and matching Zed settings. Tags preserve each released snapshot.

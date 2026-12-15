#Requires -Version 7.4
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$fixture = Join-Path $root ('fixture-' + [guid]::NewGuid())
$null = New-Item -Path $fixture -ItemType Directory
$parameters = @{
    TerminalSettings = Join-Path $fixture 'terminal.json'
    ZedSettings = Join-Path $fixture 'zed.json'
    SharedProfile = Join-Path $fixture 'profile.ps1'
    HostProfile = Join-Path $fixture 'Microsoft.PowerShell_profile.ps1'
    ThemeDirectory = Join-Path $fixture 'theme'
}
$installer = Join-Path $root 'Install-Preview.ps1'

function Assert-Palette([string] $Family, [string] $Light, [string] $Dark) {
    $wt = Get-Content -Raw -LiteralPath $parameters.TerminalSettings | ConvertFrom-Json
    $zed = Get-Content -Raw -LiteralPath $parameters.ZedSettings | ConvertFrom-Json
    $active = $wt.profiles.list | Where-Object guid -EQ $wt.defaultProfile
    $names = $wt.profiles.list.name
    $welcome = $wt.profiles.list | Where-Object name -eq 'Shan Shui Welcome'
    $workProfiles = $wt.profiles.list | Where-Object { $_.name -in 'Shan Shui Stone', 'Shan Shui Clay' }
    $preview = Get-Content -Raw -LiteralPath $parameters.SharedProfile
    $runtime = Join-Path $parameters.ThemeDirectory 'PowerShell.ps1'
    $token = $null
    $errors = $null
    $null = [Management.Automation.Language.Parser]::ParseFile($runtime, [ref] $token, [ref] $errors)
    if ($errors -or $preview -notmatch 'Shan Shui Preview' -or
        $active.name -ne "Shan Shui $Family" -or $active.font.face -ne 'JetBrainsMono NFM' -or
        $wt.theme -ne 'system' -or $wt.schemes.Count -ne 4 -or
        $names -notcontains 'Shan Shui Stone' -or $names -notcontains 'Shan Shui Clay' -or
        -not $welcome -or $welcome.commandline -notlike '* -NoExit -File "*Welcome.ps1"' -or
        $welcome.tabTitle -ne '山水 - Shan Shui' -or $welcome.startingDirectory -ne '%USERPROFILE%' -or
        -not $welcome.suppressApplicationTitle -or
        -not (Test-Path -LiteralPath (Join-Path $parameters.ThemeDirectory 'Welcome.ps1')) -or
        $welcome.backgroundImage -or $welcome.backgroundImageOpacity -ne 0 -or
        -not (Test-Path -LiteralPath (Join-Path $parameters.ThemeDirectory 'welcome-light.sixel')) -or
        -not (Test-Path -LiteralPath (Join-Path $parameters.ThemeDirectory 'welcome-dark.sixel')) -or
        -not (Test-Path -LiteralPath (Join-Path $parameters.ThemeDirectory 'welcome-light-compact.sixel')) -or
        -not (Test-Path -LiteralPath (Join-Path $parameters.ThemeDirectory 'welcome-dark-compact.sixel')) -or
        ($workProfiles | Where-Object {
            $_.backgroundImage -or $_.backgroundImageOpacity -ne 0 -or
            $_.startingDirectory -ne '%USERPROFILE%' -or
            $_.tabTitle -ne '山水 - Shan Shui' -or -not $_.suppressApplicationTitle
        }) -or
        ($wt.schemes | Where-Object name -EQ $active.colorScheme.light).background -ne $Light -or
        ($wt.schemes | Where-Object name -EQ $active.colorScheme.dark).background -ne $Dark -or
        $zed.theme.mode -ne 'system' -or $zed.terminal.env.SHAN_SHUI_PALETTE -ne $Family -or
        $zed.terminal.font_family -ne 'JetBrainsMono NFM' -or
        $zed.terminal.shell.with_arguments.title_override -ne '山水 - Shan Shui' -or
        $zed.terminal.shell.with_arguments.args -notcontains '-NoLogo' -or
        $zed.theme_overrides.($zed.theme.light).'terminal.background' -ne $Light -or
        $zed.theme_overrides.($zed.theme.dark).'terminal.background' -ne $Dark) {
        throw "$Family did not match the Windows Terminal, Zed and PowerShell fixture expectations."
    }
}

& $installer @parameters -Palette Stone
Assert-Palette Stone '#F5F5F5' '#202124'
$initialWT = Get-Content -Raw -LiteralPath $parameters.TerminalSettings | ConvertFrom-Json -AsHashtable
if ($initialWT.startupActions -ne 'new-tab --profile "Shan Shui Welcome"') {
    throw 'The welcome profile was not selected at startup.'
}
$before = @('TerminalSettings', 'ZedSettings', 'SharedProfile') | ForEach-Object {
    (Get-FileHash -LiteralPath $parameters[$_]).Hash
}
& $installer @parameters -Palette Stone
$after = @('TerminalSettings', 'ZedSettings', 'SharedProfile') | ForEach-Object {
    (Get-FileHash -LiteralPath $parameters[$_]).Hash
}
if (Compare-Object $before $after) { throw 'Reinstalling Stone changed the fixture configuration.' }

$unrelatedProfile = '# Keep this profile setting'
[IO.File]::WriteAllText($parameters.HostProfile, $unrelatedProfile + "`n# >>> Shan Shui >>>`n# v1`n# <<< Shan Shui <<<`n")
$oldZed = Get-Content -Raw -LiteralPath $parameters.ZedSettings | ConvertFrom-Json -AsHashtable
$oldZed.terminal.env.DEMO = 'keep'
$oldZed.theme_overrides.'One Dark'.'editor.background' = '#123456'
$oldZed | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $parameters.ZedSettings
$zedHash = (Get-FileHash -LiteralPath $parameters.ZedSettings).Hash
$initialWT.startupActions = 'new-tab --profile "Command Prompt"'
$initialWT | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $parameters.TerminalSettings
& $installer @parameters -Palette Clay
Assert-Palette Clay '#F5E3D9' '#2E1F1B'
$updatedWT = Get-Content -Raw -LiteralPath $parameters.TerminalSettings | ConvertFrom-Json
$newZed = Get-Content -Raw -LiteralPath $parameters.ZedSettings | ConvertFrom-Json
$backupFolder = Get-ChildItem -LiteralPath (Join-Path $parameters.ThemeDirectory 'backups') -Directory |
    Sort-Object Name -Descending | Select-Object -First 1
$backup = Get-ChildItem -LiteralPath $backupFolder.FullName -Filter '*-zed.json' -File
if ($updatedWT.startupActions -ne $initialWT.startupActions -or $newZed.terminal.env.DEMO -ne 'keep' -or
    $newZed.theme_overrides.'One Dark'.'editor.background' -ne '#123456' -or
    (Get-Content -Raw -LiteralPath $parameters.HostProfile).Trim() -ne $unrelatedProfile -or
    (Get-FileHash -LiteralPath $backup.FullName).Hash -ne $zedHash) {
    throw 'The Clay upgrade did not preserve unrelated settings and the original backup.'
}
Write-Host 'Verified fresh installation, reinstallation, palette switching, Zed integration, and backups.'

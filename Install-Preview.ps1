#Requires -Version 7.4
param(
    [ValidateSet('Stone', 'Clay')] [string] $Palette = 'Stone',
    [Parameter(Mandatory)] [string] $TerminalSettings,
    [string] $ZedSettings,
    [string] $PowerShell = 'pwsh.exe',
    [string] $SharedProfile = $PROFILE.CurrentUserAllHosts,
    [string] $HostProfile = $PROFILE.CurrentUserCurrentHost,
    [string] $ThemeDirectory = (Join-Path $HOME '.shan-shui/preview')
)

$ErrorActionPreference = 'Stop'
$assets = Join-Path $PSScriptRoot 'preview'
$palettes = Get-Content -Raw -LiteralPath (Join-Path $assets 'palettes.json') | ConvertFrom-Json -AsHashtable
$Palette = $palettes.Keys | Where-Object { $_ -eq $Palette }
$font = 'JetBrainsMono NFM'
$welcomeName = 'Shan Shui Welcome'
$tabTitle = '山水 - Shan Shui'
$profileIds = @{
    Stone = '{5bc1dd7a-5d14-47b6-951a-dec91a04ed24}'
    Clay = '{a660bc22-01bd-44e4-b41b-69d8219b8665}'
    Welcome = '{708c7cdd-e22b-4925-92de-dc31467a2c27}'
}
$ansiNames = 'black', 'red', 'green', 'yellow', 'blue', 'purple', 'cyan', 'white'
$pending = [ordered]@{}
$encoding = [Text.UTF8Encoding]::new($false)

function Get-Tint([System.Collections.IDictionary] $Colors, [string] $Name) {
    switch ($Name) {
        black { $Colors.muted }
        white { $Colors.foreground }
        default { $Colors[$Name] }
    }
}

function Read-Settings([string] $Path) {
    if (-not [IO.File]::Exists([IO.Path]::GetFullPath($Path))) { return [ordered]@{} }
    $value = Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json -AsHashtable
    if ($value -isnot [System.Collections.IDictionary]) { throw "Expected a settings object in $Path." }
    $value
}

function Add-Text([string] $Path, [string] $Value) {
    $pending[[IO.Path]::GetFullPath($Path)] = $encoding.GetBytes($Value)
}

function Remove-MarkedBlock([string] $Text, [string] $Name) {
    $namePattern = [regex]::Escape($Name)
    $Text -creplace "(?ms)^# >>> $namePattern >>>[^\S\r\n]*\r?\n.*?^# <<< $namePattern <<<[^\S\r\n]*(?:\r?\n|\z)", ''
}

$terminal = Read-Settings $TerminalSettings
$terminal.profiles ??= [ordered]@{}
if ($terminal.profiles -isnot [System.Collections.IDictionary]) {
    throw 'Windows Terminal settings must contain a profiles object.'
}
$profiles = @($terminal.profiles.list | Where-Object { $_ -and $_.guid -notin $profileIds.Values })
$schemes = @($terminal.schemes | Where-Object { $_ -and $_.name -notmatch '^Shan Shui (Stone|Clay) (Light|Dark)$' })
$terminal.theme = 'system'

foreach ($family in $palettes.Keys) {
    $names = [ordered]@{}
    foreach ($mode in 'light', 'dark') {
        $colors = $palettes[$family][$mode]
        $names[$mode] = "Shan Shui $family $($mode.Substring(0,1).ToUpperInvariant() + $mode.Substring(1))"
        $scheme = [ordered]@{
            name = $names[$mode]
            background = $colors.background
            foreground = $colors.foreground
            selectionBackground = $colors.selection
            cursorColor = $colors.red
        }
        foreach ($color in $ansiNames) {
            $tint = Get-Tint $colors $color
            $scheme[$color] = $tint
            $scheme["bright$($color.Substring(0,1).ToUpperInvariant() + $color.Substring(1))"] = $tint
        }
        $schemes += $scheme
    }
    $profiles += [ordered]@{
        guid = $profileIds[$family]
        name = "Shan Shui $family"
        tabTitle = $tabTitle
        suppressApplicationTitle = $true
        startingDirectory = '%USERPROFILE%'
        commandline = '"' + $PowerShell + '" -NoLogo'
        environment = [ordered]@{ SHAN_SHUI_PALETTE = $family }
        font = [ordered]@{ face = $font; size = 15; weight = 'normal' }
        colorScheme = $names
        cursorShape = 'bar'
        padding = '12'
        opacity = 100
        backgroundImage = ''
        backgroundImageOpacity = 0
    }
}

$directory = [IO.Path]::GetFullPath($ThemeDirectory)
$welcomeScript = Join-Path $directory 'Welcome.ps1'
$selected = $profiles | Where-Object guid -EQ $profileIds[$Palette]
$welcome = [ordered]@{}
foreach ($key in $selected.Keys) { $welcome.Add($key, $selected[$key]) }
$welcome.guid = $profileIds.Welcome
$welcome.name = $welcomeName
$welcome.commandline += ' -NoExit -File "' + $welcomeScript + '"'
$welcome.padding = '24'
$terminal.profiles.list = @($profiles) + $welcome
$terminal.schemes = $schemes
$terminal.defaultProfile = $selected.guid
if (-not $terminal.startupActions -and $terminal.firstWindowPreference -ne 'persistedWindowLayout') {
    $terminal.startupActions = 'new-tab --profile "' + $welcomeName + '"'
}
Add-Text $TerminalSettings ($terminal | ConvertTo-Json -Depth 100)

if ($ZedSettings) {
    $zed = Read-Settings $ZedSettings
    if ($zed.theme -isnot [System.Collections.IDictionary]) {
        $zed.theme = [ordered]@{ light = 'One Light'; dark = 'One Dark' }
    }
    if (-not $zed.theme.light) { $zed.theme.light = 'One Light' }
    if (-not $zed.theme.dark) { $zed.theme.dark = 'One Dark' }
    if ($zed.theme.light -eq $zed.theme.dark) { throw 'Choose distinct light and dark themes in Zed settings first.' }
    $zed.theme.mode = 'system'
    $zed.terminal ??= [ordered]@{}
    $zed.terminal.env ??= [ordered]@{}
    $zed.terminal.env.SHAN_SHUI_PALETTE = $Palette
    $zed.terminal.shell = [ordered]@{
        with_arguments = [ordered]@{
            program = $PowerShell
            args = @('-NoLogo')
            title_override = $tabTitle
        }
    }
    $zed.terminal.font_family = $font
    $zed.terminal.font_size = 20
    $zed.terminal.line_height = 'standard'
    $zed.theme_overrides ??= [ordered]@{}
    foreach ($mode in 'light', 'dark') {
        $colors = $palettes[$Palette][$mode]
        $name = $zed.theme[$mode]
        $zed.theme_overrides[$name] ??= [ordered]@{}
        $style = $zed.theme_overrides[$name]
        $style['terminal.background'] = $colors.background
        $style['terminal.ansi.background'] = $colors.background
        $style['terminal.foreground'] = $colors.foreground
        $style['terminal.bright_foreground'] = $colors.foreground
        $style['terminal.dim_foreground'] = $colors.muted
        foreach ($color in $ansiNames) {
            $tint = Get-Tint $colors $color
            $zedColor = if ($color -eq 'purple') { 'magenta' } else { $color }
            $style["terminal.ansi.$zedColor"] = $tint
            $style["terminal.ansi.bright_$zedColor"] = $tint
        }
    }
    Add-Text $ZedSettings ($zed | ConvertTo-Json -Depth 100)
}

foreach ($art in 'welcome-light.sixel', 'welcome-dark.sixel', 'welcome-light-compact.sixel', 'welcome-dark-compact.sixel') {
    $pending[(Join-Path $directory $art)] = [IO.File]::ReadAllBytes((Join-Path $assets $art))
}
$pending[$welcomeScript] = [IO.File]::ReadAllBytes((Join-Path $assets 'Welcome.ps1'))
$pending[(Join-Path $directory 'shan-shui.omp.json')] = [IO.File]::ReadAllBytes((Join-Path $assets 'shan-shui.omp.json'))
$selections = foreach ($family in $palettes.Keys) {
    foreach ($mode in 'light', 'dark') {
        "'$family-$mode' = 0x$($palettes[$family][$mode].selection.Substring(1))"
    }
}
$runtime = (Get-Content -Raw -LiteralPath (Join-Path $assets 'PowerShell.ps1')).Replace('@PALETTE@', $Palette).
    Replace('# @SELECTION_COLORS@', ($selections -join '; '))
$runtimePath = Join-Path $directory 'PowerShell.ps1'
Add-Text $runtimePath $runtime

foreach ($profilePath in @($HostProfile, $SharedProfile) | Select-Object -Unique) {
    $old = if ([IO.File]::Exists($profilePath)) { [IO.File]::ReadAllText($profilePath) } else { '' }
    $updated = Remove-MarkedBlock (Remove-MarkedBlock $old 'Shan Shui') 'Codex y Shan Shui'
    if ($profilePath -eq $SharedProfile) {
        $updated = Remove-MarkedBlock $updated 'Shan Shui Preview'
        $newline = if ($updated.Contains("`r`n")) { "`r`n" } else { "`n" }
        $escapedPath = $runtimePath.Replace("'", "''")
        $block = @(
            '# >>> Shan Shui Preview >>>'
            "& '$escapedPath'"
            '# <<< Shan Shui Preview <<<'
        ) -join $newline
        if ($updated.Length -and -not $updated.EndsWith("`n")) { $updated += $newline }
        $updated += $block + $newline
    }
    if ($updated -cne $old) { Add-Text $profilePath $updated }
}

$backup = Join-Path $directory ('backups/' + [DateTime]::Now.ToString('yyyyMMdd-HHmmss-fffffff'))
$originals = [ordered]@{}
foreach ($path in $pending.Keys) {
    $original = if ([IO.File]::Exists($path)) { ,([IO.File]::ReadAllBytes($path)) } else { $null }
    $originals[$path] = $original
}

$changed = [Collections.Generic.List[string]]::new()
$number = 0
try {
    foreach ($path in $pending.Keys) {
        $original = $originals[$path]
        if ($null -ne $original -and [Linq.Enumerable]::SequenceEqual[byte]($original, $pending[$path])) { continue }
        if ($null -ne $original) {
            $null = [IO.Directory]::CreateDirectory($backup)
            $name = "$number-$(Split-Path -Leaf $path)"
            [IO.File]::WriteAllBytes((Join-Path $backup $name), $original)
            Add-Content -LiteralPath (Join-Path $backup 'restore.txt') -Value "$name => $path"
            $number++
        }
        $null = [IO.Directory]::CreateDirectory((Split-Path -Parent $path))
        $tempFile = "$path.$([guid]::NewGuid()).tmp"
        try {
            [IO.File]::WriteAllBytes($tempFile, $pending[$path])
            [IO.File]::Move($tempFile, $path, $true)
            $changed.Add($path)
        }
        finally {
            [IO.File]::Delete($tempFile)
        }
    }
}
catch {
    foreach ($path in $changed) {
        if ($null -eq $originals[$path]) { [IO.File]::Delete($path) }
        else { [IO.File]::WriteAllBytes($path, $originals[$path]) }
    }
    throw
}

Write-Output "Shan Shui $Palette preview applied. Files updated: $($changed.Count)."
if ([IO.Directory]::Exists($backup)) { Write-Output "Backups: $backup" }

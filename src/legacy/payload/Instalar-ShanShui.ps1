#Requires -Version 7.0
[CmdletBinding()]
param(
    [string] $SettingsPath,
    [string] $ProfilePath = $PROFILE.CurrentUserCurrentHost,
    [string] $ThemeDirectory = (Join-Path $env:USERPROFILE '.shan-shui')
)

$ErrorActionPreference = 'Stop'

if (-not $SettingsPath) {
    $localAppData = [Environment]::GetFolderPath('LocalApplicationData')
    $locations = @(
        'Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json'
        'Microsoft/Windows Terminal/settings.json'
        'Packages/Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe/LocalState/settings.json'
    )
    $SettingsPath = $locations | ForEach-Object { Join-Path $localAppData $_ } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (-not $SettingsPath) {
        throw 'Abre Windows Terminal una vez o indica la ruta a settings.json con -SettingsPath.'
    }
}

$wallpaper = Join-Path $PSScriptRoot 'shan-shui-tinta.png'
$promptTheme = Join-Path $PSScriptRoot 'shan-shui.omp.json'
$wallpaperTarget = Join-Path $ThemeDirectory 'shan-shui-tinta.png'
$promptTarget = Join-Path $ThemeDirectory 'shan-shui.omp.json'
$settingsText = [IO.File]::ReadAllText($SettingsPath)
$settings = ConvertFrom-Json -InputObject $settingsText -AsHashtable
$profileText = if (Test-Path -LiteralPath $ProfilePath) { [IO.File]::ReadAllText($ProfilePath) } else { '' }

foreach ($asset in @($wallpaper, $promptTheme)) {
    if (-not (Test-Path -LiteralPath $asset -PathType Leaf)) {
        throw "Falta el archivo $asset. Extrae juntos todos los archivos del paquete."
    }
}

if (-not $settings.profiles) { $settings.profiles = @{} }
if ($settings.profiles -isnot [System.Collections.IDictionary]) {
    throw 'Se esperaba un objeto profiles en settings.json.'
}
if ($settings.profiles.defaults -and
    $settings.profiles.defaults.defaults -is [System.Collections.IDictionary] -and
    $settings.profiles.defaults.defaults.colorScheme -eq 'Shan Shui') {
    $settings.profiles.defaults.Remove('defaults')
}

$powerShell = $settings.profiles.list | Where-Object {
    $_.guid -eq '{574e775e-4f2a-5b96-ac1e-a2962a402336}'
} | Select-Object -First 1
if (-not $powerShell) {
    $powerShell = [ordered]@{
        guid = '{574e775e-4f2a-5b96-ac1e-a2962a402336}'
        name = 'PowerShell'
        source = 'Windows.Terminal.PowershellCore'
        hidden = $false
    }
    $settings.profiles.list = @($settings.profiles.list | Where-Object { $_ }) + @($powerShell)
}

$settings.defaultProfile = $powerShell.guid
$settings.theme = 'dark'
$powerShell.hidden = $false
$powerShell.colorScheme = 'Shan Shui'
$powerShell.background = '#F1ECDF'
$powerShell.foreground = '#34453A'
$powerShell.selectionBackground = '#C8D6C5'
$powerShell.backgroundImage = $wallpaperTarget
$powerShell.backgroundImageOpacity = 0.4
$powerShell.backgroundImageStretchMode = 'fill'
$powerShell.backgroundImageAlignment = 'center'
$powerShell.opacity = 100
$powerShell.useAcrylic = $false
$powerShell.cursorShape = 'bar'
$powerShell.cursorColor = '#A63229'
$powerShell.padding = '20'
if (-not $powerShell.font) { $powerShell.font = @{} }
$powerShell.font.face = 'MesloLGM Nerd Font'
$powerShell.font.size = 14
$powerShell.font.weight = 'normal'
$powerShell.intenseTextStyle = 'bold'

$scheme = [ordered]@{
    name = 'Shan Shui'
    background = '#F1ECDF'
    foreground = '#34453A'
    cursorColor = '#A63229'
    selectionBackground = '#C8D6C5'
    black = '#28382E'
    red = '#A63229'
    green = '#52765B'
    yellow = '#8B7953'
    blue = '#496E83'
    purple = '#734D6D'
    cyan = '#376C66'
    white = '#62594A'
    brightBlack = '#566254'
    brightRed = '#922D25'
    brightGreen = '#43654B'
    brightYellow = '#6F582F'
    brightBlue = '#365A71'
    brightPurple = '#634866'
    brightCyan = '#32615C'
    brightWhite = '#473F34'
}
$settings.schemes = @($settings.schemes | Where-Object { $_ -and $_.name -ne 'Shan Shui' }) + @($scheme)

$block = @'
# >>> Shan Shui >>>
Set-Alias -Name ll -Value Get-ChildItem
Set-Alias -Name grep -Value Select-String

if ($Host.Name -eq 'ConsoleHost' -and ($env:WT_SESSION -or $Host.UI.SupportsVirtualTerminal) -and
    -not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
    if (Get-Module -ListAvailable -Name PSReadLine) {
        Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
        Set-PSReadLineOption -Colors @{
            Default = "`e[38;2;52;69;58m"
            Command = "`e[38;2;53;90;66m"
            Parameter = "`e[38;2;54;90;113m"
            String = "`e[38;2;111;88;47m"
            Operator = "`e[38;2;99;72;102m"
            Variable = "`e[38;2;99;72;102m"
            Number = "`e[38;2;54;90;113m"
            Comment = "`e[38;2;86;98;84m"
            Error = "`e[38;2;166;50;41m"
            InlinePrediction = "`e[38;2;86;98;84m"
            ListPrediction = "`e[38;2;86;98;84m"
            ListPredictionSelected = "`e[49;1;38;2;52;69;58m"
        }
        try {
            Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView -ErrorAction Stop
        }
        catch {
            Write-Verbose "Shan Shui / predicciones de PSReadLine: $_"
        }
    }

    if ($env:WT_SESSION) {
        $shanShuiPrompt = __PROMPT_PATH__
        $shanShuiPosh = Get-Command oh-my-posh -CommandType Application -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($shanShuiPosh -and (Test-Path -LiteralPath $shanShuiPrompt)) {
            try {
                & $shanShuiPosh.Source init pwsh --config $shanShuiPrompt | Invoke-Expression
            }
            catch {
                Write-Verbose "Shan Shui / Oh My Posh: $_"
            }
        }

        & {
            $size = $Host.UI.RawUI.WindowSize
            $jade = "`e[38;2;82;118;91m"
            $ink = "`e[38;2;52;69;58m"
            $softInk = "`e[38;2;82;96;85m"
            $red = "`e[38;2;166;50;41m"
            $reset = "`e[0m"
            $translation = 'Crear riqueza mediante la sabiduría.'
            $spanishLines = if ($size.Width -le $translation.Length) {
                'Crear riqueza mediante', 'la sabiduría.'
            } else {
                $translation
            }

            function Format-CenteredWelcomeLine([string] $Text, [int] $Width, [string] $Style) {
                $margin = [Math]::Max(0, [Math]::Floor(($size.Width - $Width) / 2))
                (' ' * $margin) + $Style + $Text + $reset
            }

            function Format-TallWelcomeLine([string] $Text, [int] $Width, [string] $Style) {
                $logicalWidth = [Math]::Floor($size.Width / 2)
                if ($logicalWidth -le $Width) {
                    Format-CenteredWelcomeLine $Text $Width $Style
                    return
                }

                # Double-height lines use half as many columns as normal text.
                $margin = [Math]::Floor(($logicalWidth - $Width) / 2)
                $line = (' ' * $margin) + $Style + $Text + $reset
                "`e#3$line"
                "`e#4$line"
            }

            $ruleWidth = [Math]::Min(17, [Math]::Max(0, $size.Width - 2))
            $banner = @(
                Format-TallWelcomeLine '山 河' 5 ($jade + "`e[1m")
                ''
                Format-TallWelcomeLine '以智慧创造财富' 14 $ink
                ''
                foreach ($line in $spanishLines) {
                    Format-CenteredWelcomeLine $line $line.Length ($softInk + "`e[3m")
                }
                ''
                Format-TallWelcomeLine '龍' 2 ($red + "`e[1m")
                ''
                Format-CenteredWelcomeLine ('─' * $ruleWidth) $ruleWidth $jade
            )
            $topRows = [Math]::Max(0, [Math]::Floor(($size.Height - $banner.Count) / 2))
            $bottomRows = [Math]::Max(0, $size.Height - $banner.Count - $topRows - 2)
            $originalEncoding = [Console]::OutputEncoding
            try {
                if ($originalEncoding.CodePage -ne 65001) {
                    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
                }
                $content = ($banner -join "`r`n") + "`r`n"
                [Console]::Write(("`r`n" * $topRows) + $content + ("`r`n" * $bottomRows))
            }
            finally {
                if ($originalEncoding.CodePage -ne 65001) {
                    [Console]::OutputEncoding = $originalEncoding
                }
            }
        }
    }
}
# <<< Shan Shui <<<
'@
$codexBlock = @'
# >>> Codex y Shan Shui >>>
if ($env:WT_SESSION -and -not (Get-Command codex -CommandType Alias,Function -ErrorAction SilentlyContinue)) {
    function codex {
        $cli = Get-Command codex -CommandType ExternalScript,Application -ErrorAction Stop |
            Select-Object -First 1

        if ($MyInvocation.ExpectingInput) {
            $input | & $cli.Source @args
            return
        }

        # Codex uses the terminal background for the composer with a basic ANSI palette.
        $previousColorLevel = $env:FORCE_COLOR
        try {
            $env:FORCE_COLOR = '1'
            & $cli.Source @args
        }
        finally {
            $env:FORCE_COLOR = $previousColorLevel
        }
    }
}
# <<< Codex y Shan Shui <<<
'@

$defaultThemePath = Join-Path $env:USERPROFILE '.shan-shui'
$promptExpression = if ($ThemeDirectory -eq $defaultThemePath) {
    '(Join-Path $env:USERPROFILE ''.shan-shui/shan-shui.omp.json'')'
} else {
    "'" + $promptTarget.Replace("'", "''") + "'"
}
$block = $block.Replace('__PROMPT_PATH__', $promptExpression)
$managed = '(?ms)^# >>> Shan Shui >>>\r?\n.*?^# <<< Shan Shui <<<[ \t]*(?=\r?$)'
$legacy = '(?ms)^# ={42}\r?\n# 山河 — SHAN SHUI\r?\n# ={42}\r?\n.*?^Write-Host "\$\{jade\}   ─+\$\{reset\}"\r?\nWrite-Host ""(?=\r?$)'
if ($profileText -match $managed) {
    $profileUpdate = [regex]::Replace($profileText, $managed, { $block })
} elseif ($profileText -match $legacy) {
    $profileUpdate = [regex]::Replace($profileText, $legacy, { $block })
} else {
    $profileUpdate = ($profileText.TrimEnd() + "`n`n" + $block + "`n").TrimStart("`n")
}

$managedCodex = '(?ms)^# >>> Codex y Shan Shui >>>\r?\n.*?^# <<< Codex y Shan Shui <<<[ \t]*(?=\r?$)'
if ($profileUpdate -match $managedCodex) {
    $profileUpdate = [regex]::Replace($profileUpdate, $managedCodex, { $codexBlock })
} else {
    $profileUpdate = $profileUpdate.TrimEnd() + "`n`n" + $codexBlock + "`n"
}

$tokens = $null
$parseErrors = $null
$null = [System.Management.Automation.Language.Parser]::ParseInput(
    $profileUpdate, [ref] $tokens, [ref] $parseErrors
)
if ($parseErrors) { throw ($parseErrors.Message -join "`n") }

$settingsUpdate = ($settings | ConvertTo-Json -Depth 100) + [Environment]::NewLine
$null = ConvertFrom-Json -InputObject $settingsUpdate -AsHashtable
$backup = Join-Path (Join-Path $ThemeDirectory 'backups') (Get-Date -Format 'yyyyMMdd-HHmmss-fffffff')
$null = New-Item -ItemType Directory -Path $backup -Force
Copy-Item -LiteralPath $SettingsPath -Destination (Join-Path $backup 'settings.json')
if (Test-Path -LiteralPath $ProfilePath) {
    Copy-Item -LiteralPath $ProfilePath -Destination (Join-Path $backup 'Microsoft.PowerShell_profile.ps1')
}
if (Test-Path -LiteralPath $wallpaperTarget) {
    Copy-Item -LiteralPath $wallpaperTarget -Destination $backup
}

function Write-AtomicFile([string] $Path, [byte[]] $Content) {
    $directory = Split-Path -Parent $Path
    $null = New-Item -ItemType Directory -Path $directory -Force
    $tempFile = Join-Path $directory ('.shan-shui-' + [guid]::NewGuid() + '.tmp')
    try {
        [IO.File]::WriteAllBytes($tempFile, $Content)
        [IO.File]::Move($tempFile, $Path, $true)
    }
    finally {
        if (Test-Path -LiteralPath $tempFile) { Remove-Item -LiteralPath $tempFile -Force }
    }
}

if ([IO.File]::ReadAllText($SettingsPath) -cne $settingsText -or
    ((Test-Path -LiteralPath $ProfilePath) -and [IO.File]::ReadAllText($ProfilePath) -cne $profileText)) {
    throw 'La configuración cambió durante la instalación. Vuelve a ejecutar el script.'
}

$utf8 = [Text.UTF8Encoding]::new($false)
Write-AtomicFile $wallpaperTarget ([IO.File]::ReadAllBytes($wallpaper))
if (-not (Test-Path -LiteralPath $promptTarget)) {
    Write-AtomicFile $promptTarget ([IO.File]::ReadAllBytes($promptTheme))
}
Write-AtomicFile $ProfilePath ($utf8.GetBytes($profileUpdate))
Write-AtomicFile $SettingsPath ($utf8.GetBytes($settingsUpdate))

Write-Output "Shan Shui aplicado. Copia de seguridad: $backup"

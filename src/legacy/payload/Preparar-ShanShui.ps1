param([switch] $Verify)

$ErrorActionPreference = 'Stop'
$local = [Environment]::GetFolderPath('LocalApplicationData')
$aliases = Join-Path $local 'Microsoft/WindowsApps'
$links = Join-Path $local 'Microsoft/WinGet/Links'

function Find-Executable([string] $Name, [string[]] $CommonPaths) {
    foreach ($path in $CommonPaths) {
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            return $path
        }
    }
    $command = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { return $command.Source }
}

function Find-PowerShell {
    Find-Executable 'pwsh.exe' @(
        (Join-Path $env:ProgramFiles 'PowerShell/7/pwsh.exe')
        (Join-Path $links 'pwsh.exe')
        (Join-Path $aliases 'pwsh.exe')
    )
}

function Find-OhMyPosh {
    Find-Executable 'oh-my-posh.exe' @(
        (Join-Path $links 'oh-my-posh.exe')
        (Join-Path $local 'Programs/oh-my-posh/bin/oh-my-posh.exe')
        (Join-Path $env:ProgramFiles 'oh-my-posh/bin/oh-my-posh.exe')
        (Join-Path $aliases 'oh-my-posh.exe')
    )
}

function Install-Package([string] $Id) {
    $winget = Find-Executable 'winget.exe' @((Join-Path $aliases 'winget.exe'))
    if (-not $winget) {
        throw "Falta WinGet (Instalador de aplicaciones de Microsoft) para instalar $Id."
    }

    Write-Host "Instalando $Id..."
    & $winget install --id $Id --exact --source winget --silent --disable-interactivity --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        throw "WinGet no pudo instalar $Id (código $LASTEXITCODE)."
    }
    $env:Path = @(
        [Environment]::GetEnvironmentVariable('Path', 'Machine')
        [Environment]::GetEnvironmentVariable('Path', 'User')
        $aliases
        $links
        $env:Path
    ) -join ';'
}

function Find-TerminalSettings {
    $stable = 'Microsoft.WindowsTerminal_8wekyb3d8bbwe'
    $preview = 'Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe'
    $packages = Join-Path $local 'Packages'
    $paths = @(
        (Join-Path $packages "$stable/LocalState/settings.json")
        (Join-Path $local 'Microsoft/Windows Terminal/settings.json')
        (Join-Path $packages "$preview/LocalState/settings.json")
    )
    foreach ($path in $paths) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { return $path }
    }

    if (Get-AppxPackage -Name Microsoft.WindowsTerminal -ErrorAction SilentlyContinue) { return $paths[0] }
    if (Get-AppxPackage -Name Microsoft.WindowsTerminalPreview -ErrorAction SilentlyContinue) { return $paths[2] }
    if (Get-Command WindowsTerminal.exe -CommandType Application -ErrorAction SilentlyContinue) { return $paths[1] }
}

function Test-Meslo {
    $registries = @(
        'HKCU:/Software/Microsoft/Windows NT/CurrentVersion/Fonts'
        'HKLM:/Software/Microsoft/Windows NT/CurrentVersion/Fonts'
    )
    foreach ($path in $registries) {
        $key = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
        if ($key -and ($key.GetValueNames() -match '^Meslo\s*LGM\s*Nerd\s*Font\s*(Regular)?\s*(\(TrueType\))?$')) {
            return $true
        }
    }
    return $false
}

function Invoke-ShanShui([string] $Pwsh, [string[]] $InstallerArguments) {
    $installer = Join-Path $PSScriptRoot 'Instalar-ShanShui.ps1'
    & $Pwsh -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer @InstallerArguments
    if ($LASTEXITCODE -ne 0) { throw "No se aplicó Shan Shui (PowerShell: $LASTEXITCODE)." }
}

try {
    $pwsh = Find-PowerShell
    if ($Verify) {
        if (-not $pwsh) { throw 'La verificación necesita PowerShell 7.' }
        $fixture = Join-Path $PSScriptRoot 'verificacion'
        $null = New-Item -ItemType Directory -Path $fixture
        $settings = Join-Path $fixture 'settings.json'
        $profilePath = Join-Path $fixture 'Microsoft.PowerShell_profile.ps1'
        $themePath = Join-Path $fixture 'tema'
        $before = '{"profiles":{"defaults":{},"list":[{"name":"Personalizado","guid":"{a7624b31-5a54-4d4e-95d4-ebe76092f842}"}]}}'
        [IO.File]::WriteAllText($settings, $before)
        [IO.File]::WriteAllText($profilePath, '# Perfil de prueba')
        $arguments = @('-SettingsPath', $settings, '-ProfilePath', $profilePath, '-ThemeDirectory', $themePath)
        Invoke-ShanShui $pwsh $arguments
        $result = Get-Content -Raw -Encoding UTF8 -LiteralPath $settings | ConvertFrom-Json
        $profileResult = Get-Content -Raw -Encoding UTF8 -LiteralPath $profilePath
        $appearance = $result.profiles.list | Where-Object { $_.guid -eq $result.defaultProfile }
        $backup = Get-ChildItem -Directory -LiteralPath (Join-Path $themePath 'backups') | Select-Object -First 1
        $art = Join-Path $PSScriptRoot 'shan-shui-tinta.png'
        if ($result.theme -ne 'dark' -or $appearance.colorScheme -ne 'Shan Shui' -or
            $appearance.font.face -ne 'MesloLGM Nerd Font' -or -not ($result.profiles.list.name -contains 'Personalizado') -or
            $profileResult -notmatch '以智慧创造财富' -or $profileResult -notmatch '# Perfil de prueba' -or
            $profileResult -notmatch '# >>> Codex y Shan Shui >>>' -or
            -not $profileResult.Contains('$env:FORCE_COLOR = ''1''') -or
            -not $profileResult.Contains('ListPredictionSelected = "`e[49;1;38;2;52;69;58m"') -or
            [IO.File]::ReadAllText((Join-Path $backup.FullName 'settings.json')) -cne $before -or
            (Get-FileHash -LiteralPath $appearance.backgroundImage).Hash -ne (Get-FileHash -LiteralPath $art).Hash) {
            throw 'La instalación de prueba no coincide con el tema o el respaldo esperado.'
        }
        $firstProfile = [IO.File]::ReadAllText($profilePath)
        $firstSettings = [IO.File]::ReadAllText($settings)
        Invoke-ShanShui $pwsh $arguments
        if ([IO.File]::ReadAllText($profilePath) -cne $firstProfile -or
            [IO.File]::ReadAllText($settings) -cne $firstSettings) {
            throw 'La configuración cambió al repetir la instalación.'
        }
        Write-Host 'Paquete verificado en una configuración temporal.'
        exit 0
    }

    Write-Host 'Instalador de Shan Shui para Windows Terminal'
    if (-not $pwsh) {
        Install-Package 'Microsoft.PowerShell'
        $pwsh = Find-PowerShell
    }
    if (-not $pwsh) { throw 'PowerShell 7 no está disponible después de la instalación.' }

    $settings = Find-TerminalSettings
    if (-not $settings) {
        Install-Package 'Microsoft.WindowsTerminal'
        $settings = Find-TerminalSettings
    }
    if (-not $settings) { throw 'No se encontró la ubicación de Windows Terminal.' }

    $posh = Find-OhMyPosh
    if (-not $posh) {
        Install-Package 'JanDeDobbeleer.OhMyPosh'
        $posh = Find-OhMyPosh
    }
    if (-not $posh) { throw 'Oh My Posh no está disponible después de la instalación.' }
    if (-not (Test-Meslo)) {
        Write-Host 'Instalando MesloLGM Nerd Font...'
        & $posh font install meslo
        if ($LASTEXITCODE -ne 0) { throw "No se pudo instalar la fuente MesloLGM (código $LASTEXITCODE)." }
    }

    if (-not (Test-Path -LiteralPath $settings)) {
        $null = New-Item -ItemType Directory -Path (Split-Path -Parent $settings) -Force
        try {
            $file = [IO.File]::Open($settings, [IO.FileMode]::CreateNew)
            try {
                $initial = [Text.Encoding]::UTF8.GetBytes('{}')
                $file.Write($initial, 0, $initial.Length)
            } finally {
                $file.Dispose()
            }
        } catch [IO.IOException] {
            if (-not (Test-Path -LiteralPath $settings -PathType Leaf)) { throw }
        }
    }
    Invoke-ShanShui $pwsh @('-SettingsPath', $settings)
    Write-Host 'Abre una pestaña nueva de PowerShell en Windows Terminal para ver el tema.'
    exit 0
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}

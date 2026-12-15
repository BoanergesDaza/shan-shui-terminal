param(
    [ValidateSet('Stone', 'Clay')] [string] $Palette = 'Stone',
    [switch] $Verify
)

$ErrorActionPreference = 'Stop'
$local = [Environment]::GetFolderPath('LocalApplicationData')
$roaming = [Environment]::GetFolderPath('ApplicationData')
$aliases = Join-Path $local 'Microsoft/WindowsApps'
$links = Join-Path $local 'Microsoft/WinGet/Links'

function Find-Application([string] $Name, [string[]] $Locations = @()) {
    foreach ($path in $Locations + @((Join-Path $links $Name), (Join-Path $aliases $Name))) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { return $path }
    }
    $command = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { $command.Source }
}

function Install-Package([string] $Id) {
    $winget = Find-Application 'winget.exe'
    if (-not $winget) { throw "Install $Id manually, or install WinGet before running setup." }
    & $winget install --id $Id --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "WinGet could not install $Id (exit code $LASTEXITCODE)." }
    $env:Path = @(
        [Environment]::GetEnvironmentVariable('Path', 'Machine')
        [Environment]::GetEnvironmentVariable('Path', 'User')
        $links
        $aliases
        $env:Path
    ) -join ';'
}

function Find-TerminalSettings {
    $stable = 'Microsoft.WindowsTerminal_8wekyb3d8bbwe'
    $preview = 'Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe'
    $stableSettings = Join-Path $local "Packages/$stable/LocalState/settings.json"
    $previewSettings = Join-Path $local "Packages/$preview/LocalState/settings.json"
    $desktopSettings = Join-Path $local 'Microsoft/Windows Terminal/settings.json'
    foreach ($path in @($stableSettings, $desktopSettings, $previewSettings)) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { return $path }
    }
    if (Get-AppxPackage -Name Microsoft.WindowsTerminal -ErrorAction SilentlyContinue) { return $stableSettings }
    if (Get-AppxPackage -Name Microsoft.WindowsTerminalPreview -ErrorAction SilentlyContinue) { return $previewSettings }
    if (Get-Command WindowsTerminal.exe -CommandType Application -ErrorAction SilentlyContinue) { return $desktopSettings }
}

function Test-Font {
    foreach ($root in 'HKCU:', 'HKLM:') {
        $key = Get-Item -LiteralPath "$root/Software/Microsoft/Windows NT/CurrentVersion/Fonts" -ErrorAction SilentlyContinue
        if ($key -and ($key.GetValueNames() -match '^JetBrainsMono (?:NFM|Nerd Font Mono)(?: Regular)?\s*\(TrueType\)$')) {
            return $true
        }
    }
    return $false
}

try {
    $pwshLocations = @((Join-Path $env:ProgramFiles 'PowerShell/7/pwsh.exe'))
    $pwsh = Find-Application 'pwsh.exe' $pwshLocations
    if (-not $pwsh -and -not $Verify) {
        Install-Package 'Microsoft.PowerShell'
        $pwsh = Find-Application 'pwsh.exe' $pwshLocations
    }
    if (-not $pwsh) { throw 'PowerShell 7.4 or later is required.' }
    & $pwsh -NoLogo -NoProfile -NonInteractive -Command 'if ($PSVersionTable.PSVersion -lt [version]''7.4'') { exit 1 }'
    if ($LASTEXITCODE -ne 0) { throw 'Update PowerShell to 7.4 or later and run setup again.' }

    if ($Verify) {
        & $pwsh -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'Verify.ps1')
        exit $LASTEXITCODE
    }

    $terminal = Find-TerminalSettings
    if (-not $terminal) {
        Install-Package 'Microsoft.WindowsTerminal'
        $terminal = Find-TerminalSettings
    }
    if (-not $terminal) { throw 'Windows Terminal settings could not be located.' }

    $poshLocations = @(
        (Join-Path $local 'Programs/oh-my-posh/bin/oh-my-posh.exe')
        (Join-Path $env:ProgramFiles 'oh-my-posh/bin/oh-my-posh.exe')
    )
    $posh = Find-Application 'oh-my-posh.exe' $poshLocations
    if (-not $posh) {
        Install-Package 'JanDeDobbeleer.OhMyPosh'
        $posh = Find-Application 'oh-my-posh.exe' $poshLocations
    }
    if (-not $posh) { throw 'Oh My Posh could not be located.' }
    & $posh version
    if ($LASTEXITCODE -ne 0) { throw 'Oh My Posh did not start.' }
    if (-not (Test-Font)) {
        & $posh font install JetBrainsMono
        if ($LASTEXITCODE -ne 0 -or -not (Test-Font)) { throw 'JetBrainsMono NFM could not be installed.' }
    }

    $parameters = @('-Palette', $Palette, '-PowerShell', $pwsh, '-TerminalSettings', $terminal)
    $zed = Join-Path $roaming 'Zed/settings.json'
    if ((Test-Path -LiteralPath $zed -PathType Leaf) -or
        (Find-Application 'zed.exe' @((Join-Path $local 'Programs/Zed/Zed.exe')))) {
        $parameters += @('-ZedSettings', $zed)
    }
    else {
        Write-Host 'Zed was not found. Run this installer again after installing Zed to apply its terminal theme.'
    }
    $installer = Join-Path (Split-Path $PSScriptRoot -Parent) 'Install-Preview.ps1'
    & $pwsh -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer @parameters
    if ($LASTEXITCODE -ne 0) { throw "Installation failed (exit code $LASTEXITCODE)." }
    Write-Host 'Open a new Windows Terminal or Zed terminal session.'
    exit 0
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}

$window = $Host.UI.RawUI.WindowSize
$layout = if ($env:WT_SESSION -and $window.Width -ge 114 -and $window.Height -ge 24) {
    @{ Columns = 112; Rows = 19; AssetSuffix = '' }
}
elseif ($env:WT_SESSION -and $window.Width -ge 76 -and $window.Height -ge 18) {
    @{ Columns = 74; Rows = 13; AssetSuffix = '-compact' }
}

if ($layout) {
    $appsUseLight = Get-ItemPropertyValue -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name AppsUseLightTheme -ErrorAction SilentlyContinue
    $appearance = if ($appsUseLight -eq 0) { 'dark' } else { 'light' }
    $artwork = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "welcome-$appearance$($layout.AssetSuffix).sixel"))
    $bannerRow = 1 + [Math]::Floor(($window.Height - $layout.Rows) / 3)
    $bannerColumn = 1 + [Math]::Floor(($window.Width - $layout.Columns) / 2)
    [Console]::Write("`e[$bannerRow;${bannerColumn}H" + $artwork)
}
else {
    Write-Host "`e[1;31m山水`e[39m - Shan Shui`e[0m"
    Write-Host "以`e[1;33m智慧`e[0m创造`e[1;31m财富`e[0m"
    if ($window.Width -ge 37) {
        Write-Host "Crear `e[1;31mriqueza`e[0m mediante la `e[1;33msabiduría`e[0m."
    }
    else {
        Write-Host "Crear `e[1;31mriqueza`e[0m"
        Write-Host "mediante la `e[1;33msabiduría`e[0m."
    }
}
if ($env:WT_SESSION -and $window.Height -ge 10) {
    $promptRow = $window.Height - 2
    [Console]::Write("`e[$promptRow;1H")
}
else {
    Write-Host
}

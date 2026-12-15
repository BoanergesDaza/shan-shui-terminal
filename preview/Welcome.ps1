$window = $Host.UI.RawUI.WindowSize
$layout = if ($env:WT_SESSION -and $window.Width -ge 114 -and $window.Height -ge 26) {
    @{ Columns = 112; Rows = 22; AssetSuffix = '' }
}
elseif ($env:WT_SESSION -and $window.Width -ge 76 -and $window.Height -ge 20) {
    @{ Columns = 74; Rows = 15; AssetSuffix = '-compact' }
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
    $mottoMargin = [Math]::Max(0, [Math]::Floor(($window.Width - 14) / 2))
    Write-Host ((' ' * $mottoMargin) + "以`e[1;33m智慧`e[0m创造`e[1;31m财富`e[0m")
    $translation = if ($window.Width -ge 37) { 'Crear riqueza mediante la sabiduría.' } else { 'Crear riqueza', 'mediante la sabiduría.' }
    foreach ($line in $translation) {
        $margin = [Math]::Max(0, [Math]::Floor(($window.Width - $line.Length) / 2))
        Write-Host ((' ' * $margin) + $line)
    }
}
if ($env:WT_SESSION -and $window.Height -ge 10) {
    $promptRow = $window.Height - 2
    [Console]::Write("`e[$promptRow;1H")
}
else {
    Write-Host
}

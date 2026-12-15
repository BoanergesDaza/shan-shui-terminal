$window = $Host.UI.RawUI.WindowSize
$inlineBanner = $env:WT_SESSION -and $window.Width -ge 68 -and $window.Height -ge 16
if ($inlineBanner) {
    $appsUseLight = Get-ItemPropertyValue -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name AppsUseLightTheme -ErrorAction SilentlyContinue
    $appearance = if ($appsUseLight -eq 0) { 'dark' } else { 'light' }
    $artwork = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "welcome-$appearance.sixel"))
    [Console]::Write("`e[H" + $artwork + "`e[10;1H")
}
else {
    Write-Host "`e[1;31m山水`e[39m  Shan Shui`e[0m"
}
Write-Host '以智慧创造财富'
if ($window.Width -ge 37) {
    Write-Host 'Crear riqueza mediante la sabiduría.'
}
else {
    Write-Host 'Crear riqueza mediante'
    Write-Host 'la sabiduría.'
}
if ($env:WT_SESSION -and $window.Height -ge 10) {
    $promptRow = $window.Height - 2
    [Console]::Write("`e[$promptRow;1H")
}
else {
    Write-Host
}

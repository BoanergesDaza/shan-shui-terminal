$window = $Host.UI.RawUI.WindowSize
$rowsAbove = [Math]::Min(5, [Math]::Max(0, $window.Height - 7))

if ($rowsAbove -gt 0) { [Console]::Write([Environment]::NewLine * $rowsAbove) }
Write-Host "`e[1;31m山水`e[39m  Shan Shui`e[0m"
Write-Host '以智慧创造财富'
if ($window.Width -ge 37) {
    Write-Host 'Crear riqueza mediante la sabiduría.'
}
else {
    Write-Host 'Crear riqueza mediante'
    Write-Host 'la sabiduría.'
}
Write-Host

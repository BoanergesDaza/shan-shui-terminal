$window = $Host.UI.RawUI.WindowSize
$rowsAbove = if ($window.Width -lt 64) { [Math]::Min(5, [Math]::Max(0, $window.Height - 6)) } else { 1 }

if ($rowsAbove -gt 0) { [Console]::Write([Environment]::NewLine * $rowsAbove) }
Write-Host "`e[1;31m山水`e[39m  Shan Shui`e[0m"
if ($window.Width -ge 37) {
    Write-Host 'Crear riqueza mediante la sabiduría.'
}
else {
    Write-Host 'Crear riqueza mediante'
    Write-Host 'la sabiduría.'
}
Write-Host

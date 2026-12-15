$window = $Host.UI.RawUI.WindowSize
$esc = [char]27
$reset = "$esc[0m"
$translation = 'Crear riqueza mediante la sabiduría.'

function Format-WelcomeLine([string] $Text, [int] $Width, [string] $Color, [switch] $Tall) {
    if ($Tall -and $window.Width -ge (2 * ($Width + 2))) {
        $margin = [Math]::Floor(($window.Width / 2 - $Width) / 2)
        $line = (' ' * $margin) + $Color + $Text + $reset
        "$esc#3$line"
        "$esc#4$line"
    }
    else {
        $margin = [Math]::Max(0, [Math]::Floor(($window.Width - $Width) / 2))
        (' ' * $margin) + $Color + $Text + $reset
    }
}

$banner = @(
    Format-WelcomeLine '山 河' 5 "$esc[1;31m" -Tall
    ''
    Format-WelcomeLine '以智慧创造财富' 14 "$esc[1;39m" -Tall
    ''
    if ($window.Width -ge $translation.Length) {
        Format-WelcomeLine $translation $translation.Length "$esc[3;39m"
    }
    else {
        foreach ($line in 'Crear riqueza mediante', 'la sabiduría.') {
            Format-WelcomeLine $line $line.Length "$esc[3;39m"
        }
    }
    ''
    Format-WelcomeLine '龍' 2 "$esc[1;31m" -Tall
)
$padding = [Math]::Max(0, $window.Height - $banner.Count - 2)
$top = [Math]::Floor($padding / 2)
$newline = [Environment]::NewLine
[Console]::Write(($newline * $top) + ($banner -join $newline) + ($newline * ($padding - $top + 1)))

# This script is loaded by the shared PowerShell profile.
if (-not (Get-Alias -Name ll -ErrorAction SilentlyContinue)) {
    Set-Alias -Name ll -Value Get-ChildItem -Scope Global
}
if (-not (Get-Alias -Name grep -ErrorAction SilentlyContinue)) {
    Set-Alias -Name grep -Value Select-String -Scope Global
}

if ($Host.Name -ne 'ConsoleHost' -or
    -not ($Host.UI.SupportsVirtualTerminal -or $env:WT_SESSION -or $env:TERM_PROGRAM -or $env:SHAN_SHUI_PALETTE) -or
    [Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
    return
}

$family = $env:SHAN_SHUI_PALETTE
if ($family -notin 'Stone', 'Clay') { $family = '@PALETTE@' }
$appsUseLight = Get-ItemPropertyValue -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name AppsUseLightTheme -ErrorAction SilentlyContinue
$mode = if ($appsUseLight -eq 0) { 'dark' } else { 'light' }
$selectionColors = @{
    # @SELECTION_COLORS@
}

if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
    $selection = $selectionColors["$family-$mode"]
    $r = $selection -shr 16
    $g = ($selection -shr 8) -band 255
    $b = $selection -band 255
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView -Colors @{
        Default = "`e[39m"
        Command = "`e[34m"
        Comment = "`e[90m"
        Parameter = "`e[36m"
        String = "`e[32m"
        Variable = "`e[35m"
        Operator = "`e[39m"
        Number = "`e[34m"
        Error = "`e[31m"
        InlinePrediction = "`e[90m"
        ListPrediction = "`e[39m"
        ListPredictionSelected = "`e[39;48;2;$r;$g;${b}m"
    }
}

$posh = Get-Command oh-my-posh -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if ($posh) {
    & $posh.Source init pwsh --config (Join-Path $PSScriptRoot 'shan-shui.omp.json') | Invoke-Expression
}

# Preserve ANSI palette rendering for the Codex CLI.
if (-not (Get-Command codex -CommandType Alias,Function -ErrorAction SilentlyContinue)) {
    function global:codex {
        $cli = Get-Command codex -CommandType ExternalScript,Application -ErrorAction Stop |
            Select-Object -First 1
        if ($MyInvocation.ExpectingInput) {
            $input | & $cli.Source @args
            return
        }
        $previous = $env:FORCE_COLOR
        try {
            $env:FORCE_COLOR = '1'
            & $cli.Source @args
        }
        finally {
            $env:FORCE_COLOR = $previous
        }
    }
}

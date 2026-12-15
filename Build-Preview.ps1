param([switch] $Verify)

$ErrorActionPreference = 'Stop'
$compilerRoot = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319'
$compiler = Join-Path $compilerRoot 'csc.exe'
if (-not (Test-Path -LiteralPath $compiler -PathType Leaf)) {
    throw 'The 64-bit .NET Framework 4.x compiler is required.'
}

$files = @(
    'Install-Preview.ps1'
    'preview/Prepare.ps1'
    'preview/Verify.ps1'
    'preview/palettes.json'
    'preview/PowerShell.ps1'
    'preview/Welcome.ps1'
    'preview/shan-shui.omp.json'
    'preview/welcome-light.sixel'
    'preview/welcome-dark.sixel'
    'preview/welcome-light-compact.sixel'
    'preview/welcome-dark-compact.sixel'
)
$dist = New-Item -Path (Join-Path $PSScriptRoot 'dist') -ItemType Directory -Force
$work = New-Item -Path (Join-Path $dist.FullName ('preview-build-' + [guid]::NewGuid())) -ItemType Directory
$zipPath = Join-Path $work.FullName 'ShanShui.Preview.zip'
$binary = Join-Path $work.FullName 'ShanShuiTerminal-Setup.exe'
try {
    $zip = [IO.Compression.ZipFile]::Open($zipPath, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip, (Join-Path $PSScriptRoot $file), $file)
        }
    }
    finally {
        $zip.Dispose()
    }
    $arguments = @(
        '/nologo'
        '/target:exe'
        '/optimize+'
        "/out:$binary"
        "/resource:$zipPath,ShanShui.Preview"
        "/reference:$(Join-Path $compilerRoot 'System.IO.Compression.dll')"
        "/reference:$(Join-Path $compilerRoot 'System.IO.Compression.FileSystem.dll')"
        (Join-Path $PSScriptRoot 'preview/Launcher.cs')
    )
    & $compiler @arguments
    if ($LASTEXITCODE -ne 0) { throw "Compiler exit code $LASTEXITCODE." }
    if ($Verify) {
        & $binary --verify
        if ($LASTEXITCODE -ne 0) { throw "Installer verification exit code $LASTEXITCODE." }
    }
    $destination = Join-Path $dist.FullName 'ShanShuiTerminal-Setup.exe'
    [IO.File]::Move($binary, $destination, $true)
    Write-Output $destination
}
finally {
    [IO.File]::Delete($zipPath)
    [IO.File]::Delete($binary)
    [IO.Directory]::Delete($work.FullName)
}

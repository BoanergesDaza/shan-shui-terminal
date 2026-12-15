param([switch] $Verify)

$ErrorActionPreference = 'Stop'
$framework = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319'
$compiler = Join-Path $framework 'csc.exe'
if (-not (Test-Path -LiteralPath $compiler -PathType Leaf)) {
    throw 'The 64-bit .NET Framework 4.x compiler is required.'
}

$source = Join-Path $PSScriptRoot 'src/legacy'
$dist = New-Item -Path (Join-Path $PSScriptRoot 'dist') -ItemType Directory -Force
$work = Join-Path $dist.FullName ('build-' + [guid]::NewGuid())
$null = New-Item -Path $work -ItemType Directory
try {
    $payload = Join-Path $work 'ShanShui.Payload.zip'
    Compress-Archive -Path (Join-Path $source 'payload/*') -DestinationPath $payload
    $binary = Join-Path $dist.FullName 'Instalar-ShanShui.exe'
    $arguments = @(
        '/nologo'
        '/target:exe'
        '/optimize+'
        "/out:$binary"
        "/resource:$payload,ShanShui.Payload"
        "/reference:$(Join-Path $framework 'System.IO.Compression.dll')"
        "/reference:$(Join-Path $framework 'System.IO.Compression.FileSystem.dll')"
        (Join-Path $source 'ShanShuiLauncher.cs')
    )
    & $compiler @arguments
    if ($LASTEXITCODE -ne 0) { throw "Compiler exit code $LASTEXITCODE." }
    if ($Verify) {
        & $binary --verify
        if ($LASTEXITCODE -ne 0) { throw "Installer verification exit code $LASTEXITCODE." }
    }
    Write-Output $binary
}
finally {
    [IO.File]::Delete((Join-Path $work 'ShanShui.Payload.zip'))
    [IO.Directory]::Delete($work)
}

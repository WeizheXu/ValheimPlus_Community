param(
    [Parameter(Mandatory)][string]$GamePath,
    [Parameter(Mandatory)][string]$BepInExCore,
    [string]$Dotnet = 'dotnet',
    [string]$Nuget = 'nuget'
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = Split-Path $PSScriptRoot -Parent
Set-Location $repo
$env:DOTNET_CLI_HOME = Join-Path $repo 'temp/dotnet-home'
$env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
$managed = Join-Path $GamePath 'valheim_Data/Managed'
foreach ($required in @((Join-Path $managed 'assembly_valheim.dll'), (Join-Path $BepInExCore 'BepInEx.dll'))) {
    if (!(Test-Path -LiteralPath $required)) { throw "Missing build reference: $required" }
}
$staging = Join-Path $repo 'temp/game'
$stagedManaged = Join-Path $staging 'valheim_Data/Managed'
$stagedCore = Join-Path $staging 'BepInEx/core'
New-Item -ItemType Directory -Force $stagedManaged,$stagedCore | Out-Null
Copy-Item (Join-Path $managed '*.dll') $stagedManaged -Force
Copy-Item (Join-Path $BepInExCore '*.dll') $stagedCore -Force
& $Nuget restore ValheimPlus.sln -NonInteractive -Verbosity quiet
if ($LASTEXITCODE) { throw 'NuGet restore failed.' }
& $Nuget install Microsoft.NETFramework.ReferenceAssemblies.net48 -Version 1.0.3 -OutputDirectory packages -NonInteractive -Verbosity quiet
if ($LASTEXITCODE) { throw 'Reference assembly restore failed.' }
& $Dotnet run --project tools/Publicize -c Release -- $stagedManaged (Join-Path $stagedManaged 'publicized_assemblies')
if ($LASTEXITCODE) { throw 'Publicizing failed.' }
$framework = Join-Path $repo 'packages/Microsoft.NETFramework.ReferenceAssemblies.net48.1.0.3/build/.NETFramework/v4.8'
& $Dotnet build ValheimPlus.sln -c Release "-p:VALHEIM_INSTALL=$staging" '-p:DeployToGame=false' "-p:FrameworkPathOverride=$framework" -v:minimal
if ($LASTEXITCODE) { throw 'Build failed.' }
& $Dotnet run --project tests/MapPinSync -c Release
if ($LASTEXITCODE) { throw 'Map pin regression tests failed.' }
& $Dotnet run --project tests/Integration -c Release
if ($LASTEXITCODE) { throw 'Integration regression tests failed.' }
Write-Output 'Release build and regression tests passed. No game installation was modified.'

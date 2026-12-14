param([string]$OutputDirectory = 'release/community-10.5.0')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = Split-Path $PSScriptRoot -Parent
Set-Location $repo
$manifest = Get-Content thunderstore/manifest.json -Raw | ConvertFrom-Json
$dll = Join-Path $repo 'ValheimPlus/bin/Release/ValheimPlus.dll'
if (!(Test-Path -LiteralPath $dll)) { throw 'Build Release first with build-community.ps1.' }
$version = (Get-Item -LiteralPath $dll).VersionInfo.ProductVersion
$source = Get-Content ValheimPlus/ValheimPlus.cs -Raw
$numeric = [regex]::Match($source, 'NumericVersion = "([^"]+)"').Groups[1].Value
$extra = [regex]::Match($source, 'VersionExtra = "([^"]*)"').Groups[1].Value
if ($version -ne "$numeric$extra") { throw "Stale DLL: $version does not match source $numeric$extra" }
if ($manifest.version_number -ne (($numeric.Split('.'))[0..2] -join '.')) { throw 'Manifest version mismatch.' }
if ($manifest.name -notmatch '^[A-Za-z0-9_]+$') { throw 'Invalid package name.' }
$dirty = git status --porcelain --untracked-files=normal
if ($LASTEXITCODE -or $dirty) { throw 'Commit the source before packaging so the source archive matches the release.' }
$commit = git rev-parse HEAD
if ($LASTEXITCODE) { throw 'Cannot determine source commit.' }
$output = [IO.Path]::GetFullPath((Join-Path $repo $OutputDirectory))
New-Item -ItemType Directory -Force $output | Out-Null
$zipPath = Join-Path $output "$($manifest.name)-$($manifest.version_number).zip"
if (Test-Path -LiteralPath $zipPath) { throw "Package already exists: $zipPath. Choose a new output directory." }
Add-Type -AssemblyName System.IO.Compression
$zip = [IO.Compression.ZipFile]::Open($zipPath, [IO.Compression.ZipArchiveMode]::Create)
try {
    $files = [ordered]@{
        'manifest.json' = 'thunderstore/manifest.json'
        'README.md' = 'thunderstore/README.md'
        'CHANGELOG.md' = 'thunderstore/CHANGELOG.md'
        'icon.png' = 'resources/images/icon.png'
        'LICENSE.md' = 'LICENSE.md'
        'BepInEx/plugins/ValheimPlus_Community/ValheimPlus.dll' = $dll
    }
    foreach ($entry in $files.GetEnumerator()) {
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $entry.Value, $entry.Key) | Out-Null
    }
    $metadata = [ordered]@{ commit = $commit; plugin_version = $version; dll_sha256 = (Get-FileHash $dll -Algorithm SHA256).Hash }
    $writer = [IO.StreamWriter]::new($zip.CreateEntry('build-info.json').Open())
    try { $writer.Write(($metadata | ConvertTo-Json)) } finally { $writer.Dispose() }
} finally { $zip.Dispose() }
& git archive --format=zip "--output=$output/Source-$commit.zip" HEAD
if ($LASTEXITCODE) { throw 'Source archive creation failed.' }
Get-FileHash -LiteralPath $zipPath -Algorithm SHA256
Write-Output "Package: $zipPath"

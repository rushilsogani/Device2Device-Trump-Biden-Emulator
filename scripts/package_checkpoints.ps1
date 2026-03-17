Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

param(
    [string]$OutputDir = "release-assets",
    [string]$ArchiveName = "styletts2-checkpoints.zip",
    [string]$VolumeSize = "1900m"
)

$projectRoot = Split-Path -Parent $PSScriptRoot
$bidenCheckpoint = Join-Path $projectRoot "Sound_model/StyleTTS2/Models/BidenSpeech/epoch_2nd_00019.pth"
$trumpCheckpoint = Join-Path $projectRoot "Sound_model/StyleTTS2/Models/TrumpSpeech/epoch_2nd_00014.pth"

foreach ($path in @($bidenCheckpoint, $trumpCheckpoint)) {
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Missing checkpoint: $path"
    }
}

$sevenZip = Get-Command 7z -ErrorAction SilentlyContinue
if (-not $sevenZip) {
    throw "7z was not found on PATH. Install 7-Zip first, then rerun this script."
}

$outputPath = Join-Path $projectRoot $OutputDir
New-Item -ItemType Directory -Path $outputPath -Force | Out-Null

$archivePath = Join-Path $outputPath $ArchiveName
$archiveStem = [System.IO.Path]::GetFileNameWithoutExtension($ArchiveName)
Get-ChildItem -LiteralPath $outputPath -Filter "$archiveStem*" -File -ErrorAction SilentlyContinue |
    Remove-Item -Force

& $sevenZip.Source a "-tzip" "-mx=0" "-v$VolumeSize" $archivePath $bidenCheckpoint $trumpCheckpoint

Write-Host ""
Write-Host "Created split archive parts in $outputPath"
Get-ChildItem -LiteralPath $outputPath -File | Select-Object Name, Length

# Find-DuplicatePhotos.ps1
# Finds exact duplicate photos/videos (same content, any file name) under a folder.
# It never deletes anything: duplicates are MOVED into a review folder, with a CSV report.
#
# Usage (in PowerShell):
#   Dry run, only reports:   powershell -ExecutionPolicy Bypass -File .\Find-DuplicatePhotos.ps1 -PhotoFolder "D:\Photos" -DryRun
#   Move duplicates:         powershell -ExecutionPolicy Bypass -File .\Find-DuplicatePhotos.ps1 -PhotoFolder "D:\Photos"

param(
    [Parameter(Mandatory = $true)][string]$PhotoFolder,
    [string]$DuplicatesFolder,
    [switch]$DryRun
)

$PhotoFolder = (Resolve-Path -LiteralPath $PhotoFolder).Path.TrimEnd('\')
if (-not $DuplicatesFolder) { $DuplicatesFolder = Join-Path $PhotoFolder '_Duplicates_to_review' }

$exts = @('.jpg', '.jpeg', '.png', '.heic', '.heif', '.gif', '.webp', '.bmp', '.dng',
          '.mp4', '.mov', '.3gp', '.mkv', '.avi')

Write-Host "Scanning $PhotoFolder ..."
$files = Get-ChildItem -LiteralPath $PhotoFolder -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $exts -contains $_.Extension.ToLower() -and -not $_.FullName.StartsWith($DuplicatesFolder) }
Write-Host ("Found {0} photo/video files." -f $files.Count)

# Only files with the same size can be identical, so hash just those.
$sameSize = $files | Group-Object Length | Where-Object { $_.Count -gt 1 }
$report = New-Object System.Collections.Generic.List[object]
$i = 0

foreach ($group in $sameSize) {
    $i++
    Write-Progress -Activity 'Comparing files' -Status "$i of $($sameSize.Count) size groups" -PercentComplete (100 * $i / [math]::Max(1, $sameSize.Count))

    $hashed = foreach ($f in $group.Group) {
        try { [pscustomobject]@{ File = $f; Hash = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash } }
        catch { Write-Warning "Could not read $($f.FullName)" }
    }

    foreach ($dupSet in ($hashed | Group-Object Hash | Where-Object { $_.Count -gt 1 })) {
        # Keep the copy with the oldest "date modified" (usually the original); move the rest.
        $sorted = $dupSet.Group | Sort-Object { $_.File.LastWriteTime }, { $_.File.FullName.Length }
        $keep = $sorted[0].File

        foreach ($d in ($sorted | Select-Object -Skip 1)) {
            $rel  = $d.File.FullName.Substring($PhotoFolder.Length).TrimStart('\')
            $dest = Join-Path $DuplicatesFolder $rel

            if (-not $DryRun) {
                New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
                Move-Item -LiteralPath $d.File.FullName -Destination $dest
            }
            $report.Add([pscustomobject]@{
                Kept           = $keep.FullName
                Duplicate      = $d.File.FullName
                MovedTo        = $(if ($DryRun) { '(dry run - not moved)' } else { $dest })
                SizeMB         = [math]::Round($d.File.Length / 1MB, 2)
            })
        }
    }
}

$totalGB = [math]::Round((($report | Measure-Object SizeMB -Sum).Sum) / 1024, 2)

if ($report.Count -gt 0) {
    $csvFolder = $(if ($DryRun) { $PhotoFolder } else { $DuplicatesFolder })
    New-Item -ItemType Directory -Force -Path $csvFolder | Out-Null
    $csv = Join-Path $csvFolder 'duplicates_report.csv'
    $report | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8
    Write-Host "Report saved to $csv"
}

if ($DryRun) {
    Write-Host ("DRY RUN: {0} duplicate files found, {1} GB could be freed. Nothing was moved." -f $report.Count, $totalGB)
} else {
    Write-Host ("Done: {0} duplicates moved to {1} ({2} GB)." -f $report.Count, $DuplicatesFolder, $totalGB)
    Write-Host "Look through that folder. When you're happy, delete it to free the space."
}

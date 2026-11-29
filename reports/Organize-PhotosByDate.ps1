# Organize-PhotosByDate.ps1
# Sorts photos and videos into Year\Month\Day folders, using the date the photo was TAKEN.
#
# Where the date comes from, best first:
#   1. Camera data inside the photo (EXIF "Date taken")
#   2. A date in the file name (IMG_20250622_..., IMG-20250101-WA0001, Screenshot_2025-06-22...)
#   3. Windows "Date taken" / "Media created" (works for HEIC and videos)
#   4. The file's "Date modified". Less reliable, so these go into a separate "_Check_dates" folder.
#
# Files are MOVED (same drive = instant, no extra space). Every move is logged to a CSV so it can be undone.
#
# Usage:
#   Dry run:   powershell -ExecutionPolicy Bypass -File "F:\Photos\Organize-PhotosByDate.ps1" -Source "F:\Photos" -Destination "F:\Photos_Organized" -DryRun
#   Real run:  powershell -ExecutionPolicy Bypass -File "F:\Photos\Organize-PhotosByDate.ps1" -Source "F:\Photos" -Destination "F:\Photos_Organized"

param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Destination,
    [switch]$DryRun
)

Add-Type -AssemblyName System.Drawing

$Source = (Resolve-Path -LiteralPath $Source).Path.TrimEnd('\')
$Destination = $Destination.TrimEnd('\')
if ($Destination.StartsWith($Source + '\')) {
    Write-Error "The destination must not be inside the source folder. Use e.g. F:\Photos_Organized."
    exit 1
}

$exts = @('.jpg','.jpeg','.png','.heic','.heif','.gif','.webp','.bmp','.dng',
          '.mp4','.mov','.3gp','.mkv','.avi')
$exifExts = @('.jpg','.jpeg')
$skipFolder = Join-Path $Source '_Duplicates_to_review'
$monthNames = @('','01 January','02 February','03 March','04 April','05 May','06 June',
                '07 July','08 August','09 September','10 October','11 November','12 December')
$shell = New-Object -ComObject Shell.Application
$minDate = Get-Date '1990-01-01'
$maxDate = (Get-Date).AddDays(1)

function Test-Date($d) { return ($d -ne $null -and $d -ge $minDate -and $d -le $maxDate) }

function Get-ExifDate($path) {
    $fs = $null; $img = $null
    try {
        $fs = [System.IO.File]::OpenRead($path)
        $img = [System.Drawing.Image]::FromStream($fs, $false, $false)
        foreach ($id in 36867, 36868, 306) {   # DateTimeOriginal, DateTimeDigitized, DateTime
            if ($img.PropertyIdList -contains $id) {
                $s = [System.Text.Encoding]::ASCII.GetString($img.GetPropertyItem($id).Value).Trim([char]0).Trim()
                $d = [datetime]::MinValue
                if ([datetime]::TryParseExact($s, 'yyyy:MM:dd HH:mm:ss', $null, 'None', [ref]$d)) { return $d }
            }
        }
    } catch { } finally {
        if ($img) { $img.Dispose() }
        if ($fs) { $fs.Dispose() }
    }
    return $null
}

function Get-NameDate($name) {
    if ($name -match '(?<!\d)((?:19|20)\d{2})[-_.]?(0[1-9]|1[0-2])[-_.]?(0[1-9]|[12]\d|3[01])(?!\d)') {
        try { return Get-Date -Year ([int]$matches[1]) -Month ([int]$matches[2]) -Day ([int]$matches[3]) -Hour 12 -Minute 0 -Second 0 } catch { }
    }
    return $null
}

function Get-ShellDate($file) {
    try {
        $item = $shell.Namespace($file.DirectoryName).ParseName($file.Name)
        foreach ($prop in 'System.Photo.DateTaken', 'System.Media.DateEncoded') {
            $v = $item.ExtendedProperty($prop)
            if ($v) { return ([datetime]$v).ToLocalTime() }
        }
    } catch { }
    return $null
}

Write-Host "Scanning $Source ..."
$files = Get-ChildItem -LiteralPath $Source -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $exts -contains $_.Extension.ToLower() -and -not $_.FullName.StartsWith($skipFolder) }
Write-Host ("Found {0} photo/video files." -f $files.Count)

$log = New-Object System.Collections.Generic.List[object]
$planned = @{}
$i = 0
$counts = @{ 'Camera data' = 0; 'File name' = 0; 'Windows' = 0; 'Date modified' = 0 }

foreach ($f in $files) {
    $i++
    if ($i % 50 -eq 0) {
        Write-Progress -Activity 'Organizing' -Status "$i of $($files.Count)" -PercentComplete (100 * $i / $files.Count)
    }

    $date = $null; $how = $null
    if ($exifExts -contains $f.Extension.ToLower()) { $d = Get-ExifDate $f.FullName; if (Test-Date $d) { $date = $d; $how = 'Camera data' } }
    if (-not $date) { $d = Get-NameDate $f.Name; if (Test-Date $d) { $date = $d; $how = 'File name' } }
    if (-not $date) { $d = Get-ShellDate $f; if (Test-Date $d) { $date = $d; $how = 'Windows' } }
    if (-not $date) { $date = $f.LastWriteTime; $how = 'Date modified' }
    $counts[$how]++

    $root = $(if ($how -eq 'Date modified') { Join-Path $Destination '_Check_dates' } else { $Destination })
    $dir = Join-Path $root ('{0}\{1}\{2}' -f $date.Year, $monthNames[$date.Month], $date.ToString('yyyy-MM-dd'))

    # Avoid overwriting: add _1, _2 ... if the name is already taken.
    $target = Join-Path $dir $f.Name
    $n = 1
    while ((Test-Path -LiteralPath $target) -or $planned.ContainsKey($target.ToLower())) {
        $target = Join-Path $dir ('{0}_{1}{2}' -f $f.BaseName, $n, $f.Extension)
        $n++
    }
    $planned[$target.ToLower()] = $true

    if (-not $DryRun) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Move-Item -LiteralPath $f.FullName -Destination $target
    }
    $log.Add([pscustomobject]@{ From = $f.FullName; To = $target; DateUsed = $date.ToString('yyyy-MM-dd'); DateSource = $how })
}

$logPath = $(if ($DryRun) { Join-Path $Source 'organize_preview.csv' } else { Join-Path $Destination 'organize_log.csv' })
if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $Destination | Out-Null }
$log | Export-Csv -LiteralPath $logPath -NoTypeInformation -Encoding UTF8

Write-Host ''
Write-Host ("Dates found from camera data: {0}" -f $counts['Camera data'])
Write-Host ("Dates found from file name:   {0}" -f $counts['File name'])
Write-Host ("Dates found from Windows:     {0}" -f $counts['Windows'])
Write-Host ("Only 'date modified' (go to _Check_dates): {0}" -f $counts['Date modified'])
if ($DryRun) {
    Write-Host "DRY RUN: nothing was moved. Preview saved to $logPath"
} else {
    Write-Host "Done. Photos are in $Destination. Log saved to $logPath"
}

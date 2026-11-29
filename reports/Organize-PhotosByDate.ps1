# Organize-PhotosByDate.ps1
# Sorts photos and videos into folders by date taken, and optionally by phone model and place.
#
#   Default:            Year\Month\Day                       2025\06 June\2025-06-22
#   -ByModel:           Phone\Year\Month\Day                 OnePlus 8T\2025\06 June\2025-06-22
#   -ByPlace:           ...\Day + place                      ...\2025-06-22 Panpoli
#
# Date taken comes from (best first): camera data in the photo, a date in the file name,
# Windows "Date taken"/"Media created", and finally "Date modified" (those go to "_Check_dates").
#
# Phone model comes from the camera data. WhatsApp images go to "WhatsApp", screenshots to
# "Screenshots", and anything without camera data to "Unknown phone".
#
# Place names (-ByPlace) need the internet: the photo's GPS position, rounded to about 1 km, is
# sent to OpenStreetMap (nominatim.openstreetmap.org), one lookup per second. Results are cached
# in place_cache.json so the dry run and real run don't repeat lookups. Photos without GPS get no place.
#
# Files are MOVED (same drive = instant). Every move is logged to a CSV so it can be undone.
#
# Usage:
#   Dry run:  powershell -ExecutionPolicy Bypass -File "F:\Photos\Organize-PhotosByDate.ps1" -Source "F:\Photos" -Destination "F:\Photos_Organized" -ByModel -ByPlace -DryRun
#   Real run: (same, without -DryRun)

param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Destination,
    [switch]$ByModel,
    [switch]$ByPlace,
    [switch]$DryRun
)

Add-Type -AssemblyName System.Drawing
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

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

# Friendly names for model codes. Add your own here if a folder name looks cryptic.
$modelNames = @{
    'KB2001' = 'OnePlus 8T'; 'KB2003' = 'OnePlus 8T'; 'KB2005' = 'OnePlus 8T'; 'KB2000' = 'OnePlus 8T'
}

# ---------- place cache ----------
$cachePath = Join-Path $Source 'place_cache.json'
$placeCache = @{}
if (Test-Path -LiteralPath $cachePath) {
    try { (Get-Content -LiteralPath $cachePath -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $placeCache[$_.Name] = $_.Value } } catch { }
}
$lastLookup = [datetime]::MinValue
$lookupFailed = $false

function Test-Date($d) { return ($d -ne $null -and $d -ge $minDate -and $d -le $maxDate) }

function Clean-Name([string]$s) {
    if (-not $s) { return $null }
    $s = ($s -replace '[\\/:*?"<>|]', ' ' -replace '\s+', ' ').Trim().Trim('.')
    if ($s) { return $s } else { return $null }
}

function Read-Ascii($img, $id) {
    if ($img.PropertyIdList -contains $id) {
        return [System.Text.Encoding]::ASCII.GetString($img.GetPropertyItem($id).Value).Trim([char]0).Trim()
    }
    return $null
}

function Read-GpsCoord($img, $valueId, $refId) {
    if (-not (($img.PropertyIdList -contains $valueId) -and ($img.PropertyIdList -contains $refId))) { return $null }
    $b = $img.GetPropertyItem($valueId).Value
    if ($b.Length -lt 24) { return $null }
    $parts = for ($k = 0; $k -lt 3; $k++) {
        $num = [BitConverter]::ToUInt32($b, $k * 8); $den = [BitConverter]::ToUInt32($b, $k * 8 + 4)
        if ($den -eq 0) { 0 } else { $num / $den }
    }
    $v = $parts[0] + $parts[1] / 60 + $parts[2] / 3600
    $ref = [System.Text.Encoding]::ASCII.GetString($img.GetPropertyItem($refId).Value).Trim([char]0).Trim()
    if ($ref -eq 'S' -or $ref -eq 'W') { $v = -$v }
    return $v
}

# Reads date, make/model and GPS from a JPEG in one pass.
function Get-JpegInfo($path) {
    $info = @{ Date = $null; Make = $null; Model = $null; Lat = $null; Lon = $null }
    $fs = $null; $img = $null
    try {
        $fs = [System.IO.File]::OpenRead($path)
        $img = [System.Drawing.Image]::FromStream($fs, $false, $false)
        foreach ($id in 36867, 36868, 306) {
            $s = Read-Ascii $img $id
            $d = [datetime]::MinValue
            if ($s -and [datetime]::TryParseExact($s, 'yyyy:MM:dd HH:mm:ss', $null, 'None', [ref]$d)) { $info.Date = $d; break }
        }
        $info.Make = Read-Ascii $img 271
        $info.Model = Read-Ascii $img 272
        $info.Lat = Read-GpsCoord $img 2 1
        $info.Lon = Read-GpsCoord $img 4 3
    } catch { } finally {
        if ($img) { $img.Dispose() }
        if ($fs) { $fs.Dispose() }
    }
    return $info
}

function Get-ShellInfo($file) {
    $info = @{ Date = $null; Make = $null; Model = $null; Lat = $null; Lon = $null }
    try {
        $item = $shell.Namespace($file.DirectoryName).ParseName($file.Name)
        foreach ($prop in 'System.Photo.DateTaken', 'System.Media.DateEncoded') {
            $v = $item.ExtendedProperty($prop)
            if ($v) { $info.Date = ([datetime]$v).ToLocalTime(); break }
        }
        $info.Make = $item.ExtendedProperty('System.Photo.CameraManufacturer')
        $info.Model = $item.ExtendedProperty('System.Photo.CameraModel')
        $lat = $item.ExtendedProperty('System.GPS.LatitudeDecimal')
        $lon = $item.ExtendedProperty('System.GPS.LongitudeDecimal')
        if ($lat -ne $null -and $lon -ne $null) { $info.Lat = [double]$lat; $info.Lon = [double]$lon }
    } catch { }
    return $info
}

# Google Takeout keeps the real date and GPS in a .json file next to each photo, e.g.
# "IMG_1234.jpg.json" or "IMG_1234.jpg.supplemental-metadata.json" (long names get cut short).
$jsonIndex = @{}
function Get-TakeoutInfo($file) {
    $info = @{ Date = $null; Lat = $null; Lon = $null }
    $dir = $file.DirectoryName
    if (-not $jsonIndex.ContainsKey($dir)) {
        $jsonIndex[$dir] = @(Get-ChildItem -LiteralPath $dir -Filter '*.json' -File -ErrorAction SilentlyContinue)
    }
    $jsons = $jsonIndex[$dir]
    if ($jsons.Count -eq 0) { return $info }

    $name = $file.Name
    $origName = $name -replace '-(edited|bearbeitet|modifié)(?=\.[^.]+$)', ''   # edited copies share the original's json
    $match = $null
    foreach ($j in $jsons) {
        $stem = $j.Name.Substring(0, $j.Name.Length - 5)   # drop ".json"
        foreach ($n in @($name, $origName)) {
            if ($stem.StartsWith($n, [StringComparison]::OrdinalIgnoreCase) -or
                ($stem.Length -ge 30 -and $n.StartsWith($stem, [StringComparison]::OrdinalIgnoreCase))) { $match = $j; break }
        }
        if ($match) { break }
    }
    if (-not $match) { return $info }
    try {
        $m = Get-Content -LiteralPath $match.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
        $ts = $m.photoTakenTime.timestamp
        if ($ts) { $info.Date = ([DateTimeOffset]::FromUnixTimeSeconds([int64]$ts)).LocalDateTime }
        foreach ($g in $m.geoData, $m.geoDataExif) {
            if ($g -and ([double]$g.latitude -ne 0 -or [double]$g.longitude -ne 0)) { $info.Lat = [double]$g.latitude; $info.Lon = [double]$g.longitude; break }
        }
    } catch { }
    return $info
}

function Get-NameDate($name) {
    if ($name -match '(?<!\d)((?:19|20)\d{2})[-_.]?(0[1-9]|1[0-2])[-_.]?(0[1-9]|[12]\d|3[01])(?!\d)') {
        try { return Get-Date -Year ([int]$matches[1]) -Month ([int]$matches[2]) -Day ([int]$matches[3]) -Hour 12 -Minute 0 -Second 0 } catch { }
    }
    return $null
}

function Get-PhoneName($file, $make, $model) {
    if ($file.Name -match '-WA\d+') { return 'WhatsApp' }
    if ($file.Name -match '(?i)screenshot|screen_?recording') { return 'Screenshots' }
    $make = Clean-Name $make; $model = Clean-Name $model
    if (-not $model) { return 'Unknown phone' }
    if ($modelNames.ContainsKey($model)) { return $modelNames[$model] }
    if ($make -and -not $model.ToLower().StartsWith($make.ToLower().Split(' ')[0])) {
        # e.g. Make "Apple" + Model "iPhone 15 Pro Max" -> keep model only; Make "samsung" + "SM-S918B" -> "samsung SM-S918B"
        if ($make -notmatch '(?i)^apple') { return Clean-Name "$make $model" }
    }
    return $model
}

function Get-PlaceName($lat, $lon) {
    if ($lat -eq $null -or $lon -eq $null -or ($lat -eq 0 -and $lon -eq 0)) { return $null }
    $key = '{0:F2},{1:F2}' -f $lat, $lon
    if ($placeCache.ContainsKey($key)) { return $placeCache[$key] }
    if ($script:lookupFailed) { return $null }
    $wait = 1100 - ((Get-Date) - $script:lastLookup).TotalMilliseconds
    if ($wait -gt 0) { Start-Sleep -Milliseconds ([int]$wait) }
    $script:lastLookup = Get-Date
    try {
        $url = 'https://nominatim.openstreetmap.org/reverse?format=jsonv2&zoom=14&accept-language=en&lat={0}&lon={1}' -f $key.Split(',')[0], $key.Split(',')[1]
        $r = Invoke-RestMethod -Uri $url -Headers @{ 'User-Agent' = 'PersonalPhotoOrganizer/1.0' } -TimeoutSec 20
        $a = $r.address
        $name = $null
        foreach ($field in 'village','town','city','suburb','hamlet','municipality','county','state_district','state','country') {
            if ($a.$field) { $name = $a.$field; break }
        }
        $name = Clean-Name $name
        $placeCache[$key] = $name
        return $name
    } catch {
        Write-Warning "Place lookup failed (no internet?). Continuing without place names."
        $script:lookupFailed = $true
        return $null
    }
}

Write-Host "Scanning $Source ..."
$files = Get-ChildItem -LiteralPath $Source -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $exts -contains $_.Extension.ToLower() -and -not $_.FullName.StartsWith($skipFolder) }
Write-Host ("Found {0} photo/video files." -f $files.Count)
if ($ByPlace) { Write-Host "Looking up place names. The first run can take a while (about 1 second per new area)." }

$log = New-Object System.Collections.Generic.List[object]
$planned = @{}
$i = 0
$counts = @{ 'Camera data' = 0; 'Google Takeout' = 0; 'File name' = 0; 'Windows' = 0; 'Date modified' = 0 }
$withPlace = 0

foreach ($f in $files) {
    $i++
    if ($i % 25 -eq 0) {
        Write-Progress -Activity 'Organizing' -Status "$i of $($files.Count)" -PercentComplete (100 * $i / $files.Count)
    }
    $ext = $f.Extension.ToLower()

    $info = @{ Date = $null; Make = $null; Model = $null; Lat = $null; Lon = $null }
    if ($exifExts -contains $ext) { $info = Get-JpegInfo $f.FullName }

    $date = $null; $how = $null
    if (Test-Date $info.Date) { $date = $info.Date; $how = 'Camera data' }
    if (-not $date -or ($ByPlace -and $info.Lat -eq $null)) {
        $t = Get-TakeoutInfo $f
        if (-not $date -and (Test-Date $t.Date)) { $date = $t.Date; $how = 'Google Takeout' }
        if ($info.Lat -eq $null -and $t.Lat -ne $null) { $info.Lat = $t.Lat; $info.Lon = $t.Lon }
    }
    if (-not $date) { $d = Get-NameDate $f.Name; if (Test-Date $d) { $date = $d; $how = 'File name' } }

    # Ask Windows for anything still missing (date, model or GPS).
    $needShell = (-not $date) -or ($ByModel -and -not $info.Model) -or ($ByPlace -and $info.Lat -eq $null)
    if ($needShell) {
        $s = Get-ShellInfo $f
        if (-not $date -and (Test-Date $s.Date)) { $date = $s.Date; $how = 'Windows' }
        if (-not $info.Model) { $info.Make = $s.Make; $info.Model = $s.Model }
        if ($info.Lat -eq $null) { $info.Lat = $s.Lat; $info.Lon = $s.Lon }
    }
    if (-not $date) { $date = $f.LastWriteTime; $how = 'Date modified' }
    $counts[$how]++

    $phone = $(if ($ByModel) { Get-PhoneName $f $info.Make $info.Model } else { $null })
    $place = $(if ($ByPlace) { Get-PlaceName $info.Lat $info.Lon } else { $null })
    if ($place) { $withPlace++ }

    $root = $Destination
    if ($how -eq 'Date modified') { $root = Join-Path $root '_Check_dates' }
    if ($phone) { $root = Join-Path $root $phone }
    $dayFolder = $date.ToString('yyyy-MM-dd')
    if ($place) { $dayFolder = "$dayFolder $place" }
    $dir = Join-Path $root ('{0}\{1}\{2}' -f $date.Year, $monthNames[$date.Month], $dayFolder)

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
    $log.Add([pscustomobject]@{
        From = $f.FullName; To = $target; DateUsed = $date.ToString('yyyy-MM-dd'); DateSource = $how
        Phone = $phone; Place = $place
    })
}

if ($ByPlace) {
    try { $placeCache | ConvertTo-Json | Set-Content -LiteralPath $cachePath -Encoding UTF8 } catch { }
}

$logPath = $(if ($DryRun) { Join-Path $Source 'organize_preview.csv' } else { Join-Path $Destination 'organize_log.csv' })
if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $Destination | Out-Null }
$log | Export-Csv -LiteralPath $logPath -NoTypeInformation -Encoding UTF8

Write-Host ''
Write-Host ("Dates from camera data: {0}" -f $counts['Camera data'])
Write-Host ("Dates from Google Takeout info: {0}" -f $counts['Google Takeout'])
Write-Host ("Dates from file name:   {0}" -f $counts['File name'])
Write-Host ("Dates from Windows:     {0}" -f $counts['Windows'])
Write-Host ("Only 'date modified' (go to _Check_dates): {0}" -f $counts['Date modified'])
if ($ByModel) {
    Write-Host ''
    Write-Host 'Photos per phone:'
    $log | Group-Object Phone | Sort-Object Count -Descending | ForEach-Object { Write-Host ("  {0,-28} {1}" -f $_.Name, $_.Count) }
}
if ($ByPlace) { Write-Host ''; Write-Host ("Photos with a place name: {0} of {1}" -f $withPlace, $files.Count) }
Write-Host ''
if ($DryRun) {
    Write-Host "DRY RUN: nothing was moved. Preview saved to $logPath"
} else {
    Write-Host "Done. Photos are in $Destination. Log saved to $logPath"
}

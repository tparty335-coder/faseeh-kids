# Reversible Play Asset Delivery cutover script for `units_6_to_28` (49.88 MB).
# Modes:
#   -DryRun   (default): prints exact directories & MB without changing files.
#   -Apply             : moves Units 6-28 into android\units_6_to_28\src\main\assets\
#                        so `flutter build appbundle --release -PenablePad=true` creates
#                        a ~42 MB initial download on Google Play Internal Testing.
#   -Rollback          : moves Units 6-28 back into assets\ for inline APK sideloading.
param(
  [string]$ProjectRoot = "D:\Projects\faseeh_kids",
  [switch]$Apply,
  [switch]$Rollback
)

$letters = @(
  'ha','kha','dal','dhaal','raa','zaay','seen','sheen','saad','daad',
  'taa_t','dhaa','ayn','ghayn','faa','qaaf','kaaf','laam','meem','noon',
  'haa_end','waaw','yaa'
)
$roots = @(
  'assets\audio\lessons', 'assets\images\lessons',
  'assets\audio\games\fishing', 'assets\audio\games\beehive',
  'assets\audio\games\circus', 'assets\audio\games\match',
  'assets\audio\games\coloring',
  'assets\images\games\fishing', 'assets\images\games\beehive',
  'assets\images\games\circus', 'assets\images\games\words',
  'assets\images\games\match', 'assets\images\games\coloring'
)

$packAssetsRoot = Join-Path $ProjectRoot "android\units_6_to_28\src\main"
$totalBytes = 0
$moved = 0

foreach ($r in $roots) {
  foreach ($l in $letters) {
    $rel = Join-Path $r $l
    $src = if ($Rollback) { Join-Path $packAssetsRoot $rel } else { Join-Path $ProjectRoot $rel }
    $dst = if ($Rollback) { Join-Path $ProjectRoot $rel } else { Join-Path $packAssetsRoot $rel }
    if (Test-Path $src) {
      $bytes = (Get-ChildItem $src -Recurse -File | Measure-Object -Property Length -Sum).Sum
      $totalBytes += [long]$bytes
      $moved++
      if ($Apply -or $Rollback) {
        $parent = Split-Path $dst -Parent
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
        Move-Item -Path $src -Destination $dst -Force
      }
    }
  }
}

$mode = if ($Apply) { "APPLY" } elseif ($Rollback) { "ROLLBACK" } else { "DRY-RUN" }
Write-Host ("[{0}] units_6_to_28: {1} directories ({2:N2} MB)." -f $mode, $moved, ($totalBytes / 1MB))
if (-not $Apply -and -not $Rollback) {
  Write-Host "Next on Play Internal Testing: run with -Apply, remove those 23-letter entries from pubspec.yaml, and build with -PenablePad=true."
}

# Dry-run inventory for moving Units 6-28 (ح -> ي) into Play Asset Delivery `units_6_to_28`.
# Read-only: does NOT mutate pubspec.yaml or move assets so sideloaded APK testing keeps working.
param([string]$ProjectRoot = "D:\Projects\faseeh_kids")

$letters = @(
  'ha','kha','dal','dhaal','raa','zaay','seen','sheen','saad','daad',
  'taa_t','dhaa','ayn','ghayn','faa','qaaf','kaaf','laam','meem','noon',
  'haa_end','waaw','yaa'
)

$roots = @(
  'assets\audio\lessons',
  'assets\images\lessons',
  'assets\audio\games\fishing',
  'assets\audio\games\beehive',
  'assets\audio\games\circus',
  'assets\audio\games\match',
  'assets\audio\games\coloring',
  'assets\images\games\fishing',
  'assets\images\games\beehive',
  'assets\images\games\circus',
  'assets\images\games\words',
  'assets\images\games\match',
  'assets\images\games\coloring'
)

$totalBytes = 0
$dirCount = 0
foreach ($r in $roots) {
  foreach ($l in $letters) {
    $full = Join-Path (Join-Path $ProjectRoot $r) $l
    if (Test-Path $full) {
      $bytes = (Get-ChildItem $full -Recurse -File | Measure-Object -Property Length -Sum).Sum
      $totalBytes += [long]$bytes
      $dirCount++
    }
  }
}

Write-Host ("PAD units_6_to_28 dry-run: {0} directories, {1:N2} MB ready to move on Play Internal Testing cutover." -f $dirCount, ($totalBytes / 1MB))

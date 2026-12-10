# Captures the TolongLah App screens used on the website, in English, Malay and Chinese.
#
#   powershell -ExecutionPolicy Bypass -File tools/app-screens/capture.ps1
#   powershell -ExecutionPolicy Bypass -File tools/app-screens/capture.ps1 -Ref 89a7c6d
#
# The App repo is only read: `git archive` exports the chosen commit (default HEAD) into a temp folder,
# website_screens_test.dart is copied into that export's test/ folder and run with flutter test.
# The PNGs land in src/assets/screens/app/ (<screen>-<lang>.png, 780 x 1688).
param(
  [string]$App = 'D:\Tolong Lah APP\TolongLah-Flutter',
  [string]$Ref = 'HEAD',
  [switch]$Keep
)
$ErrorActionPreference = 'Stop'
$site = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$out = Join-Path $site 'src\assets\screens\app'
$work = Join-Path ([IO.Path]::GetTempPath()) ("tl-web-screens-" + [guid]::NewGuid().ToString('N').Substring(0, 8))

$commit = (git -C $App rev-parse --short $Ref).Trim()
$version = (git -C $App show "${Ref}:pubspec.yaml" | Select-String '^version:').ToString().Trim()
Write-Host "App $commit ($version) -> $work"

New-Item -ItemType Directory -Force $work | Out-Null
$tar = Join-Path $work 'app.tar'
git -C $App archive --format=tar -o $tar $Ref
tar -xf $tar -C $work
Remove-Item $tar

Copy-Item (Join-Path $PSScriptRoot 'website_screens_test.dart') (Join-Path $work 'test\website_screens_test.dart')

Push-Location $work
try {
  flutter pub get --offline
  if ($LASTEXITCODE -ne 0) { flutter pub get }
  if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
  $env:WEB_SCREENS = '1'
  flutter test test/website_screens_test.dart
  if ($LASTEXITCODE -ne 0) { throw 'screenshot test failed' }
} finally {
  Remove-Item Env:WEB_SCREENS -ErrorAction SilentlyContinue
  Pop-Location
}

New-Item -ItemType Directory -Force $out | Out-Null
Copy-Item (Join-Path $work 'apk\screens\website\*.png') $out -Force
"App commit $commit, $version, captured $(Get-Date -Format 'yyyy-MM-dd')" | Set-Content -Encoding utf8 (Join-Path $out 'SOURCE.txt')
Get-ChildItem $out -Filter *.png | Select-Object Name, Length | Format-Table -AutoSize

if ($Keep) { Write-Host "Kept $work" } else { Remove-Item -Recurse -Force $work }

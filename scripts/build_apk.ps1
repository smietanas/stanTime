$versionLine = Get-Content -LiteralPath 'pubspec.yaml' | Where-Object { $_ -match '^version:\s*(.+)$' } | Select-Object -First 1
$version = $versionLine -replace '^version:\s*', ''
$appVersion, $buildNumber = $version.Split('+')

flutter build apk --release --dart-define=APP_VERSION=$appVersion --dart-define=APP_BUILD_NUMBER=$buildNumber
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$apk = 'build\app\outputs\flutter-apk\app-release.apk'
if (-not (Test-Path -LiteralPath $apk)) { throw 'Nie znaleziono zbudowanego APK' }

New-Item -ItemType Directory -Path 'docs' -Force | Out-Null
$apkName = "stanTime-$appVersion.apk"
Copy-Item -LiteralPath $apk -Destination (Join-Path 'docs' $apkName) -Force

$update = Get-Content -LiteralPath 'update.json' -Raw | ConvertFrom-Json
$update.version = $appVersion
$update.buildNumber = [int]$buildNumber
$update.apkUrl = "https://smietanas.github.io/stanTime/$apkName"
($update | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath 'docs\update.json' -Encoding UTF8

Write-Output "APK: docs\$apkName"
Write-Output "Manifest: docs\update.json ($appVersion+$buildNumber)"

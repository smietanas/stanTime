$versionLine = Get-Content -LiteralPath 'pubspec.yaml' | Where-Object { $_ -match '^version:\s*(.+)$' } | Select-Object -First 1
$version = $versionLine -replace '^version:\s*', ''
$appVersion, $buildNumber = $version.Split('+')

flutter build apk --release --dart-define=APP_VERSION=$appVersion --dart-define=APP_BUILD_NUMBER=$buildNumber
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$apk = 'build\app\outputs\flutter-apk\app-release.apk'
if (-not (Test-Path -LiteralPath $apk)) { throw 'Nie znaleziono zbudowanego APK' }

New-Item -ItemType Directory -Path 'instalka' -Force | Out-Null
$apkName = "stanTime-$appVersion.apk"
Copy-Item -LiteralPath $apk -Destination (Join-Path 'instalka' $apkName) -Force

$releaseUrl = "https://github.com/smietanas/stanTime/releases/download/v$appVersion/app-release.apk"
$info = Get-Content -LiteralPath 'version.json' -Raw | ConvertFrom-Json
$info.version = $appVersion
$info.url = $releaseUrl
($info | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath 'version.json' -Encoding UTF8

Write-Output "APK: instalka\$apkName"
Write-Output "version.json: $appVersion -> $releaseUrl"

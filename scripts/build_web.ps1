$versionLine = Get-Content -LiteralPath 'pubspec.yaml' | Where-Object { $_ -match '^version:\s*(.+)$' } | Select-Object -First 1
$version = $versionLine -replace '^version:\s*', ''
$appVersion, $buildNumber = $version.Split('+')

flutter build web --release --base-href /stanTime/ --dart-define=APP_VERSION=$appVersion --dart-define=APP_BUILD_NUMBER=$buildNumber --output docs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

New-Item -ItemType File -Path 'docs\.nojekyll' -Force | Out-Null

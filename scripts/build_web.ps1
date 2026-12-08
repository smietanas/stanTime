$versionLine = Get-Content -LiteralPath 'pubspec.yaml' | Where-Object { $_ -match '^version:\s*(.+)$' } | Select-Object -First 1
$version = $versionLine -replace '^version:\s*', ''
$appVersion, $buildNumber = $version.Split('+')

$backup = Join-Path $env:TEMP 'stan_time_release_backup'
if (Test-Path -LiteralPath $backup) { Remove-Item -LiteralPath $backup -Recurse -Force }
New-Item -ItemType Directory -Path $backup -Force | Out-Null

$releaseFiles = @()
if (Test-Path -LiteralPath 'docs') {
    $releaseFiles += Get-ChildItem -LiteralPath 'docs' -Filter 'stanTime-*.apk'
    $releaseFiles += Get-ChildItem -LiteralPath 'docs' -Filter 'update.json'
}
foreach ($file in $releaseFiles) {
    Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $backup $file.Name) -Force
}

flutter build web --release --base-href /stanTime/ --dart-define=APP_VERSION=$appVersion --dart-define=APP_BUILD_NUMBER=$buildNumber --output docs
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

foreach ($file in Get-ChildItem -LiteralPath $backup) {
    Copy-Item -LiteralPath $file.FullName -Destination (Join-Path 'docs' $file.Name) -Force
}
New-Item -ItemType File -Path 'docs\.nojekyll' -Force | Out-Null

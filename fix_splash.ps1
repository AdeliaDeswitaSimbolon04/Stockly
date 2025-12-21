$content = Get-Content "lib\splash_screen.dart" -Raw
$content = $content -replace '"assets/logo.png"', '"lib/assets/logo.png"'
Set-Content "lib\splash_screen.dart" -Value $content -NoNewline
Write-Host "Fixed splash_screen.dart"

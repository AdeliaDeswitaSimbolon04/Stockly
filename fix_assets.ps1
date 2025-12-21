$files = @(
    "lib\tambah_barang_page.dart",
    "lib\profile_page.dart"
)

foreach ($file in $files) {
    $content = Get-Content $file -Raw
    $content = $content -replace '"assets/', '"lib/assets/'
    Set-Content $file -Value $content -NoNewline
}

Write-Host "Asset paths updated successfully"

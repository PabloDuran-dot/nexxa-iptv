# ============================================================
#  Conexa-TV  ·  Compilar APK UNIVERSAL, FIRMADO (release)
#  - 64 bits (arm64) + 32 bits (armv7) en un solo APK
#  - Instala en TABLET, CELULAR y TV (nuevos y viejos)
#  Uso:  powershell -ExecutionPolicy Bypass -File .\compilar-conexa.ps1
# ============================================================
$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

# --- Firma ---
$env:XTREAM_KEYSTORE_FILE     = (Join-Path $PSScriptRoot "conexa-release.jks")
$env:XTREAM_KEYSTORE_PASSWORD = "Conexa2026TV"
$env:XTREAM_KEY_ALIAS         = "conexa"
$env:XTREAM_KEY_PASSWORD      = "Conexa2026TV"
$env:XT_SKIP_FFMPEG_SIDECAR   = "0"

Write-Host ""
Write-Host "== 0/3  Limpieza (borra cache para tomar SIEMPRE la ultima version) ==" -ForegroundColor Cyan
Remove-Item -Recurse -Force ".\dist" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force ".\.astro" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force ".\node_modules\.vite" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force ".\src-tauri\gen\android\app\src\main\assets" -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force ".\src-tauri\gen\android\app\build\outputs\apk" -ErrorAction SilentlyContinue
Write-Host "Cache borrada." -ForegroundColor DarkGray

Write-Host ""
Write-Host "== 1/3  Arquitecturas 64 y 32 bits (Rust) ==" -ForegroundColor Cyan
rustup target add aarch64-linux-android armv7-linux-androideabi

Write-Host ""
Write-Host "== 2/3  Compilando RELEASE firmado (64+32 bits, tarda) ==" -ForegroundColor Cyan
pnpm tauri android build --apk --target aarch64 --target armv7

Write-Host ""
Write-Host "== 3/3  Resultado ==" -ForegroundColor Cyan
$apk = Get-ChildItem -Recurse "src-tauri\gen\android\app\build\outputs\apk" -Filter *.apk -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "*universal*release*" -and $_.Name -notlike "*unsigned*" } |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $apk) {
    $apk = Get-ChildItem -Recurse "src-tauri\gen\android\app\build\outputs\apk" -Filter *.apk -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "*release*" -and $_.Name -notlike "*unsigned*" } |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
}
if ($apk) {
    $dest = Join-Path ([Environment]::GetFolderPath("Desktop")) "Conexa-TV.apk"
    Copy-Item $apk.FullName $dest -Force
    $mb = [math]::Round((Get-Item $dest).Length / 1MB, 1)
    $hora = (Get-Item $dest).LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
    Write-Host "LISTO. APK firmado universal ($mb MB, generado $hora) - instala en tablet, celular y TV:" -ForegroundColor Green
    Write-Host $dest -ForegroundColor Green
    Start-Process explorer.exe "/select,`"$dest`""
} else {
    Write-Host "No encontre el APK release. Revisa si hubo error rojo arriba y pasamelo." -ForegroundColor Yellow
}
Write-Host ""
Read-Host "Presiona Enter para cerrar"

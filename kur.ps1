$ErrorActionPreference = "Stop"

$repo = "https://raw.githubusercontent.com/medasdemir/MyHotkey/main"
$folder = "$env:LOCALAPPDATA\MyHotkey"

Write-Host "MyHotkey kuruluyor..." -ForegroundColor Cyan

# AutoHotkey kontrolü
$ahk = Get-ChildItem "$env:ProgramFiles\AutoHotkey" -Filter "AutoHotkey64.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if (-not $ahk) {
    Write-Host "AutoHotkey kuruluyor..."

    winget install --id AutoHotkey.AutoHotkey -e --silent --accept-package-agreements --accept-source-agreements

    $ahk = Get-ChildItem "$env:ProgramFiles\AutoHotkey" -Filter "AutoHotkey64.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
}

if (-not $ahk) {
    throw "AutoHotkey bulunamadı. Kurulum tamamlanamadı."
}

# Klasör oluştur
New-Item -ItemType Directory -Path $folder -Force | Out-Null

# Güncel AHK dosyasını indir
$scriptPath = "$folder\Hotkey.ahk"
Invoke-WebRequest "$repo/GoogleAra_TamEkran.ahk" -OutFile $scriptPath

# Masaüstü kısayolu oluştur
$desktop = [Environment]::GetFolderPath("Desktop")
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut("$desktop\MyHotkey.lnk")

$link.TargetPath = $ahk.FullName
$link.Arguments = "`"$scriptPath`""
$link.WorkingDirectory = $folder
$link.IconLocation = $ahk.FullName
$link.Save()

# Hotkey'i başlat
Start-Process $ahk.FullName -ArgumentList "`"$scriptPath`""

Write-Host "MyHotkey başarıyla kuruldu!" -ForegroundColor Green

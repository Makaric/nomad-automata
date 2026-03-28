# =============================================
# OASIS BACKUP SCRIPT
# Войд Номад — автоматизация бэкапов Оазиса
# =============================================

$oasisDir = "F:\Workspace\Oasis"
$backupRoot = "F:\Workspace\backups"
$timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm"
$backupDir = Join-Path $backupRoot "Oasis_$timestamp"

# --- Локальный бэкап ---
Write-Host "[*] Создаю локальный бэкап: $backupDir" -ForegroundColor Cyan

if (!(Test-Path $oasisDir)) {
    Write-Host "[!] Папка Oasis не найдена: $oasisDir" -ForegroundColor Red
    exit 1
}

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
Copy-Item -Path "$oasisDir\*" -Destination $backupDir -Recurse -Force
Write-Host "[+] Локальный бэкап готов: $backupDir" -ForegroundColor Green

# --- Синхронизация с облаком ---
Write-Host "[*] Синхронизация с облаком..." -ForegroundColor Cyan

try {
    rclone sync $backupDir "MyCloud:Oasis_Backups" --progress
    Write-Host "[+] Облачная синхронизация завершена успешно." -ForegroundColor Green
} catch {
    Write-Host "[!] Ошибка синхронизации с облаком: $_" -ForegroundColor Red
}

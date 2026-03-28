# =============================================
# WASTELAND SWEEPER — Downloads Cleaner
# Кочевник путешествует налегке.
# =============================================

param(
    [string]$TargetDir = "E:\download",
    [int]$MaxAgeDays = 14,
    [switch]$DryRun
)

$cutoff = (Get-Date).AddDays(-$MaxAgeDays)
$mode = if ($DryRun) { "[DRY RUN]" } else { "[LIVE]" }

Write-Host "=== WASTELAND SWEEPER $mode ===" -ForegroundColor Magenta
Write-Host "Target:   $TargetDir" -ForegroundColor Cyan
Write-Host "Max age:  $MaxAgeDays days (before $($cutoff.ToString('yyyy-MM-dd')))" -ForegroundColor Cyan
Write-Host ""

if (!(Test-Path $TargetDir)) {
    Write-Host "[!] Target directory not found: $TargetDir" -ForegroundColor Red
    exit 1
}

$staleFiles = Get-ChildItem -Path $TargetDir -File -Recurse |
    Where-Object { $_.LastWriteTime -lt $cutoff -and $_.Name -notmatch "\[KEEP\]" -and $_.Extension -notmatch "\.(exe|iso|zip|rar|pdf)$" }

if ($staleFiles.Count -eq 0) {
    Write-Host "[*] Clean. Nothing to sweep." -ForegroundColor Green
    exit 0
}

$totalSize = 0

foreach ($file in $staleFiles) {
    $sizeMB = [math]::Round($file.Length / 1MB, 2)
    $totalSize += $file.Length

    if ($DryRun) {
        Write-Host "[SKIP] $($file.FullName) ($sizeMB MB, $($file.LastWriteTime.ToString('yyyy-MM-dd')))" -ForegroundColor Yellow
    } else {
        try {
            Remove-Item -Path $file.FullName -Force
            Write-Host "[DEL]  $($file.FullName) ($sizeMB MB)" -ForegroundColor Red
        } catch {
            Write-Host "[ERR]  $($file.FullName): $_" -ForegroundColor DarkRed
        }
    }
}

$totalMB = [math]::Round($totalSize / 1MB, 2)
Write-Host ""
Write-Host "=== Summary ===" -ForegroundColor Magenta
Write-Host "Files:  $($staleFiles.Count)" -ForegroundColor Cyan
Write-Host "Size:   $totalMB MB" -ForegroundColor Cyan

if ($DryRun) {
    Write-Host "Mode:   DRY RUN — nothing was deleted." -ForegroundColor Yellow
    Write-Host "Run without -DryRun to sweep for real." -ForegroundColor Yellow
} else {
    Write-Host "Mode:   LIVE — swept clean." -ForegroundColor Green
}

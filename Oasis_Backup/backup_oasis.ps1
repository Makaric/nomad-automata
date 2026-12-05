# Oasis Backup: one local and remote directory per snapshot.
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()][string]$OasisDir = 'F:\Workspace\Oasis',
    [ValidateNotNullOrEmpty()][string]$BackupRoot = 'F:\Workspace\backups',
    [ValidateNotNullOrEmpty()][string]$CloudRoot = 'MyCloud:Oasis_Backups',
    [switch]$LocalOnly
)

$ErrorActionPreference = 'Stop'
$stamp = [DateTime]::UtcNow.ToString('yyyy-MM-dd_HH-mm-ss')
$id = [Guid]::NewGuid().ToString('N')
$snapshotName = "Oasis_$($stamp)Z_$id"
$localReady = $false
$backupDir = $null
$stagingDir = $null

try {
    $source = Get-Item -LiteralPath $OasisDir
    if ($source.PSProvider.Name -ne 'FileSystem' -or -not $source.PSIsContainer) {
        throw "The Oasis source must be a filesystem directory: $OasisDir"
    }

    $sourcePath = [IO.Path]::GetFullPath($source.FullName).TrimEnd([char[]]@('/', '\'))
    $rootPath = [IO.Path]::GetFullPath(
        $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BackupRoot)
    ).TrimEnd([char[]]@('/', '\'))
    $sourcePrefix = $sourcePath + [IO.Path]::DirectorySeparatorChar
    $comparison = [StringComparison]::OrdinalIgnoreCase
    if ($rootPath.Equals($sourcePath, $comparison) -or $rootPath.StartsWith($sourcePrefix, $comparison)) {
        throw 'BackupRoot must be outside the source directory.'
    }

    $backupDir = Join-Path $BackupRoot $snapshotName
    $stagingDir = Join-Path $BackupRoot "$snapshotName.partial"
    if (-not (Test-Path -LiteralPath $BackupRoot -PathType Container)) {
        [void][IO.Directory]::CreateDirectory(
            $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BackupRoot)
        )
    }
    if (Test-Path -LiteralPath $stagingDir) {
        throw "Staging path already exists: $stagingDir"
    }
    [void][IO.Directory]::CreateDirectory(
        $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($stagingDir)
    )
    Get-ChildItem -LiteralPath $source.FullName -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $stagingDir -Recurse -Force
    }
    Rename-Item -LiteralPath $stagingDir -NewName $snapshotName
    $localReady = $true
    Write-Host "[+] Local snapshot: $backupDir" -ForegroundColor Green

    if ($LocalOnly) {
        exit 0
    }

    $rclone = Get-Command rclone -CommandType Application | Select-Object -First 1
    $cloudBase = $CloudRoot.TrimEnd('/')
    if ($cloudBase.EndsWith(':')) {
        $cloudDir = "$cloudBase$snapshotName"
    } else {
        $cloudDir = "$cloudBase/$snapshotName"
    }
    & $rclone.Source copy $backupDir $cloudDir --immutable --create-empty-src-dirs --progress
    $rcloneExit = $LASTEXITCODE
    if ($rcloneExit -ne 0) {
        throw "rclone failed (exit code $rcloneExit). The remote snapshot may be incomplete."
    }

    Write-Host "[+] Remote snapshot: $cloudDir" -ForegroundColor Green
    exit 0
} catch {
    [Console]::Error.WriteLine("[!] Backup failed: $($_.Exception.Message)")
    if ($localReady) {
        [Console]::Error.WriteLine("[!] Local snapshot retained: $backupDir")
    } elseif ($stagingDir -and (Test-Path -LiteralPath $stagingDir)) {
        [Console]::Error.WriteLine("[!] Incomplete local copy retained: $stagingDir")
    }
    exit 1
}

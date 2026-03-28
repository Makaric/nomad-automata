# Nomad Automata

PowerShell automation scripts for digital nomads. Keep your machine clean, your data backed up, and your mind free.

## Scripts

### Wasteland Sweeper

Cleans stale files from your Downloads folder.

```powershell
# Preview what would be deleted (safe)
.\Wasteland_Sweeper\sweeper.ps1 -DryRun

# Delete files older than 14 days
.\Wasteland_Sweeper\sweeper.ps1

# Custom age threshold
.\Wasteland_Sweeper\sweeper.ps1 -MaxAgeDays 7
```

**Safety features:**
- `-DryRun` flag — always preview before deleting
- `[KEEP]` tag — add `[KEEP]` to any filename to make it immune to sweeping
- Configurable `-TargetDir` and `-MaxAgeDays`

### Oasis Backup

Creates timestamped local backups of your Obsidian vault and syncs to cloud via rclone.

```powershell
.\Oasis_Backup\backup_oasis.ps1
```

- Local backup to `F:\Workspace\backups\Oasis_YYYY-MM-DD_HH-mm\`
- Cloud sync via `rclone` (configure your remote as `MyCloud`)

## Requirements

- PowerShell 5.1+
- [rclone](https://rclone.org/) (for cloud sync in Oasis Backup)

## License

MIT

---
**Made by Makaric & The AI Tandem**

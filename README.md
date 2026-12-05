# Nomad Automata

PowerShell automation scripts for digital nomads. Keep your machine clean, your data backed up, and your mind free.

## Scripts

### Wasteland Sweeper

Recursively scans `E:\download` by default for files last modified more than
14 days ago. Set `-TargetDir` to the exact folder you want to inspect.

Start with a preview. Replace the example path with yours:

```powershell
.\Wasteland_Sweeper\sweeper.ps1 -TargetDir 'D:\Example\Downloads' -MaxAgeDays 14 -DryRun
```

Review the target and listed files. Only rerun without `-DryRun` if you want
to delete them; the script does not move files to the Recycle Bin. It skips
filenames marked `[KEEP]` and files with `.exe`, `.iso`, `.zip`, `.rar`, or
`.pdf` extensions.

### Oasis Backup

Creates timestamped **local** copies of your Obsidian vault. Review the vault
and backup paths in the script before running it.

> **Cloud warning:** The current script uses [rclone sync](https://rclone.org/commands/rclone_sync/)
> to mirror the latest local copy into `MyCloud:Oasis_Backups`. It may remove
> destination files absent from the latest copy. This is not cloud snapshot
> history. Do not point the script at a folder with files you want to retain.

## Requirements

- PowerShell 5.1+
- [rclone](https://rclone.org/) (for cloud sync in Oasis Backup)

## License

MIT

---
**Made by Makaric & The AI Tandem**

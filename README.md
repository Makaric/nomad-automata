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

Creates a uniquely named snapshot of your Obsidian vault under the local
backup root. The defaults are `F:\Workspace\Oasis` for the vault and
`F:\Workspace\backups` for the backup root. Override those paths for your machine.

Start with a local-only run (replace the example paths):

```powershell
.\Oasis_Backup\backup_oasis.ps1 -OasisDir 'D:\Example\Oasis' -BackupRoot 'D:\Example\Backups' -LocalOnly
```

Without `-LocalOnly`, the script copies the snapshot to its own subfolder
under `MyCloud:Oasis_Backups` using `rclone copy --immutable`. Set `-CloudRoot`
to use a different configured rclone destination. The script does not prune
older snapshots or existing files left by the previous mirror setup.

If the upload fails, the script exits with an error and keeps the completed
local snapshot. A failed upload may leave a partial remote snapshot. To restore,
copy the contents of a completed snapshot into a separate folder and verify it
before replacing any live vault files.

## Requirements

- PowerShell 5.1+
- [rclone](https://rclone.org/) (for cloud sync in Oasis Backup)

## License

MIT

---
**Made by Makaric & The AI Tandem**

# Windows Tools

![License](https://img.shields.io/github/license/SoyAlinsua/windows-tools)

Small PowerShell and batch scripts for everyday Windows tasks, from quick network fixes to cleaning up Unreal Engine projects.

Every script that deletes or changes something asks before it does, and the PowerShell scripts support `-WhatIf` so you can preview the result first.

## Scripts

| Script                                                           | What it does                                                                                                                                                          | Admin? |
| ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------ |
| [`dev/Clean-UnrealProject.ps1`](dev/Clean-UnrealProject.ps1)     | Deletes the temporary folders of an Unreal Engine project (`Intermediate`, `DerivedDataCache`, optionally `Saved` and `Binaries`) to free space and fix broken builds | No     |
| [`maintenance/Backup-Folder.ps1`](maintenance/Backup-Folder.ps1) | Backs up a folder with robocopy: copies new and changed files, never deletes from the backup, and logs the results                                                    | No     |
| [`quick/net-fix.bat`](quick/net-fix.bat)                         | Fixes common internet problems: clears the DNS cache, releases your IP address and gets a new one through DHCP                                                        | Yes    |

## Requirements

Windows 10 or 11. The PowerShell scripts work in Windows PowerShell 5.1 (built into Windows) and PowerShell 7.

## Running the PowerShell scripts

Windows blocks scripts downloaded from the internet by default. To run one:

1. Open PowerShell in the `windows-tools` folder, then unblock the script once (right-click → **Properties** → **Unblock**), or:
   ```powershell
   Unblock-File .\dev\Clean-UnrealProject.ps1
   ```
2. Preview what it would do with `-WhatIf`:
   ```powershell
   .\dev\Clean-UnrealProject.ps1 -ProjectPath "D:\Unreal\MyGame" -WhatIf
   ```
3. Run it for real by leaving out `-WhatIf`. It asks before deleting each folder.

If Windows still refuses, run a single script without changing your settings:
```powershell
powershell -ExecutionPolicy Bypass -File .\dev\Clean-UnrealProject.ps1 -ProjectPath "D:\Unreal\MyGame"
```

Every PowerShell script has built-in help:
```powershell
Get-Help .\dev\Clean-UnrealProject.ps1 -Full
```

## Running the batch scripts

Double-click the `.bat` file. Scripts marked **Admin? Yes** in the table need **right-click → Run as administrator**.

## License

Windows Tools is released under the [MIT License](LICENSE).
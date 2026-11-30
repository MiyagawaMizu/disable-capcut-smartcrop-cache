# Block CapCut SmartCrop Cache

> Forked / adapted from [ChrisTitusTech/block-razer](https://github.com/ChrisTitusTech/block-razer).

Stop CapCut PC from silently filling up your SSD with heavy `SmartCrop` cache files.

This lightweight PowerShell script automatically detects your current Windows user profile, wipes existing data inside `%LOCALAPPDATA%\CapCut\User Data\Cache\SmartCrop`, and applies a `Deny Write` NTFS permission rule so CapCut cannot regenerate cache inside that folder—without breaking the app.

## Features

- **One-Line Execution:** Run directly from PowerShell via `irm | iex` without manually downloading files.
- **Universal User Support:** Automatically detects the current Windows user's `%LOCALAPPDATA%` directory—works on any PC without hardcoded usernames.
- **Auto-Elevation:** Automatically prompts for Administrator privileges if not already running as Admin.
- **Clean & Lock:** Wipes existing files inside `SmartCrop` (or creates the folder if missing) and applies a `Deny Write` NTFS ACL rule.

## Usage

### Option 1: Quick One-Line Command (Recommended)

1. Press `Win + X` and select **Terminal** or **PowerShell**.
2. Paste and run the following command:
   ```powershell
   irm https://raw.githubusercontent.com/MiyagawaMizu/disable-capcut-smartcrop-cache/refs/heads/main/block-smartcrop.ps1 | iex
   ```
3. Click **Yes** when prompted by User Account Control (UAC) to allow Administrator access.

### Option 2: Run the Script File Locally

- Download `block-smartcrop.ps1` (or clone this repository).
- Right-click `block-smartcrop.ps1` and select **Run with PowerShell**.
- Click **Yes** on the UAC prompt.

## How to Revert (Unlock)

If you ever need to restore write permissions so CapCut can use the `SmartCrop` folder again, open **PowerShell as Administrator** and run:

```powershell
icacls "$env:LOCALAPPDATA\CapCut\User Data\Cache\SmartCrop" /reset /T
```

## Credits

- Original concept & ACL blocking approach forked from [ChrisTitusTech/block-razer](https://github.com/ChrisTitusTech/block-razer).

## Disclaimer

This script modifies NTFS Access Control Lists (ACLs) solely for the purpose of preventing CapCut from writing to the `SmartCrop` cache folder. Use at your own risk. Always back up important data before running scripts that modify system settings or file permissions.
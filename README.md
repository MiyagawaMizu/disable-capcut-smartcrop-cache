# Block CapCut SmartCrop Cache

A lightweight PowerShell script that clears and locks write permissions on CapCut's `SmartCrop` cache folder (`%LOCALAPPDATA%\CapCut\User Data\Cache\SmartCrop`), preventing CapCut from continuously generating heavy cache files on your drive.

## Features

- **Universal User Support:** Automatically detects the current Windows user's `%LOCALAPPDATA%` directory—works on any PC without hardcoded usernames.
- **Auto-Elevation:** Automatically prompts for Administrator privileges if not already running as Admin.
- **Clean & Lock:** Wipes existing files inside `SmartCrop` (or creates the folder if missing) and applies a `Deny Write` NTFS ACL rule.

## Usage

### Option 1: Run the Script File
1. Download `block-smartcrop.ps1` (or clone this repository).
2. Right-click `block-smartcrop.ps1` and select **Run with PowerShell**.
3. Click **Yes** when prompted by User Account Control (UAC) to allow Administrator access.

### Option 2: Run via PowerShell Terminal
Open PowerShell and execute:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\block-smartcrop.ps1"
# Resolve the current user's LocalAppData path before elevation
$localAppData = if ($args.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace($args[0])) {
    $args[0]
} else {
    $env:LOCALAPPDATA
}

# Automatically elevate to Administrator (supports both local .ps1 file and irm | iex)
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    if (-not [string]::IsNullOrWhiteSpace($PSCommandPath)) {
        $argList = @(
            "-NoProfile",
            "-ExecutionPolicy", "Bypass",
            "-File", "`"$PSCommandPath`"",
            "`"$localAppData`""
        )
    } else {
        $scriptUrl = "https://raw.githubusercontent.com/MiyagawaMizu/disable-capcut-smartcrop-cache/refs/heads/main/block-smartcrop.ps1"
        $encodedCmd = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes("& ([scriptblock]::Create((irm '$scriptUrl'))) '$localAppData'"))
        $argList = @(
            "-NoProfile",
            "-ExecutionPolicy", "Bypass",
            "-EncodedCommand", $encodedCmd
        )
    }
    Start-Process powershell.exe -ArgumentList $argList -Verb RunAs
    exit
}

$targetFolder = Join-Path -Path $localAppData -ChildPath "CapCut\User Data\Cache\SmartCrop"

# Create the target folder if it does not exist
if (-NOT (Test-Path -Path $targetFolder)) {
    New-Item -ItemType Directory -Path $targetFolder -Force | Out-Null
    Write-Host "Created folder: $targetFolder" -ForegroundColor Cyan
} else {
    # Clear existing cache files inside SmartCrop before locking
    Get-ChildItem -Path $targetFolder -Force | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Cleared existing cache inside SmartCrop." -ForegroundColor Yellow
}

# Configure ACL to deny Write permissions for the Users group and the current account
$acl = Get-Acl -Path $targetFolder

$denyUsersRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    "Users",
    "Write",
    "ContainerInherit,ObjectInherit",
    "None",
    "Deny"
)

$currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$denyCurrentUserRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $currentUser,
    "Write",
    "ContainerInherit,ObjectInherit",
    "None",
    "Deny"
)

$acl.AddAccessRule($denyUsersRule)
$acl.AddAccessRule($denyCurrentUserRule)
Set-Acl -Path $targetFolder -AclObject $acl

Write-Host "Successfully locked write permissions for: $targetFolder" -ForegroundColor Green
Pause
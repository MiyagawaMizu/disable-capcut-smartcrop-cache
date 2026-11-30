# Resolve the current user's LocalAppData path before elevation
$localAppData = if ($args.Count -gt 0 -and -not [string]::IsNullOrWhiteSpace($args[0])) {
    $args[0]
} else {
    $env:LOCALAPPDATA
}

# Automatically elevate to Administrator and pass the current user's LocalAppData path
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    $argList = @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", "`"$PSCommandPath`"",
        "`"$localAppData`""
    )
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
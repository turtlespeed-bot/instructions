<#
.SYNOPSIS
    Form 4 remote printing setup, section 2: start PreFormServer.

.DESCRIPTION
    Starts PreFormServer.exe in this window, listening on localhost only, and
    leaves it running. Closing the window stops the server.
    With -RegisterLogonTask it instead registers a Task Scheduler task that
    starts the server at logon, and exits. Normal PowerShell is enough.

.PARAMETER PreFormDir
    Folder that holds PreFormServer.exe. Default: C:\PreFormServer

.PARAMETER Port
    Port for the Local API. Default: 44388 (Formlabs' own examples use it).

.PARAMETER RegisterLogonTask
    Register a "PreFormServer" logon task instead of starting now.
    Do this only once the manual setup works end to end.

.EXAMPLE
    .\02-start-preformserver.ps1 -PreFormDir C:\PreFormServer
.EXAMPLE
    .\02-start-preformserver.ps1 -RegisterLogonTask
#>
[CmdletBinding()]
param(
    [string]$PreFormDir = 'C:\PreFormServer',
    [int]$Port = 44388,
    [switch]$RegisterLogonTask
)
$ErrorActionPreference = 'Stop'

$exe = Join-Path $PreFormDir 'PreFormServer.exe'
if (-not (Test-Path $exe)) {
    throw "PreFormServer.exe not found in $PreFormDir. Pass -PreFormDir with the right folder (see section 1)."
}

if ($RegisterLogonTask) {
    $action = New-ScheduledTaskAction -Execute $exe -Argument "--port $Port" -WorkingDirectory $PreFormDir
    $trigger = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
    Register-ScheduledTask -TaskName 'PreFormServer' -Action $action -Trigger $trigger -Force | Out-Null
    Write-Host "Registered task 'PreFormServer': starts at logon on port $Port." -ForegroundColor Green
    Write-Host "Remove it with: Unregister-ScheduledTask -TaskName PreFormServer"
    exit 0
}

$inUse = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($inUse) {
    $owner = (Get-Process -Id $inUse[0].OwningProcess -ErrorAction SilentlyContinue).ProcessName
    if ($owner -eq 'PreFormServer') {
        Write-Host "PreFormServer is already running on port $Port." -ForegroundColor Green
        exit 0
    }
    throw "Port $Port is already used by '$owner'. Close it (often a second PreForm) and run this again."
}

Write-Host "Starting PreFormServer on 127.0.0.1:$Port. Wait for 'READY FOR INPUT' (first start can take a minute)."
Write-Host "Leave this window open. Check from another window: curl.exe http://127.0.0.1:$Port/devices/"
Set-Location $PreFormDir
& $exe --port $Port

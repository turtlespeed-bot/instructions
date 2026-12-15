<#
.SYNOPSIS
    Form 4 remote printing setup, section 1: check the laptop prerequisites.

.DESCRIPTION
    Read-only. Reports the network profile, whether PreFormServer.exe is found,
    whether the printer answers on the network, and the sleep timeout on AC power.
    Changes nothing. Normal PowerShell is enough.

.PARAMETER PreFormDir
    Folder that holds PreFormServer.exe. If not given, common folders are searched.

.PARAMETER PrinterIp
    Optional. The Form 4's IP address, to check it is reachable from the laptop.

.EXAMPLE
    .\01-check-prereqs.ps1 -PreFormDir C:\PreFormServer -PrinterIp <printer-ip>
#>
[CmdletBinding()]
param(
    [string]$PreFormDir,
    [string]$PrinterIp
)
$ErrorActionPreference = 'Stop'
$failures = 0
function Pass($msg) { Write-Host "PASS  $msg" -ForegroundColor Green }
function Fail($msg) { Write-Host "FAIL  $msg" -ForegroundColor Red; $script:failures++ }
function Info($msg) { Write-Host "INFO  $msg" }

# Network profile must be Private, or the SSH firewall rule does not apply.
foreach ($p in Get-NetConnectionProfile) {
    if ($p.NetworkCategory -eq 'Private' -or $p.NetworkCategory -eq 'DomainAuthenticated') {
        Pass "Network '$($p.InterfaceAlias)' is $($p.NetworkCategory)"
    } else {
        Fail "Network '$($p.InterfaceAlias)' is $($p.NetworkCategory). Fix (admin): Set-NetConnectionProfile -InterfaceAlias `"$($p.InterfaceAlias)`" -NetworkCategory Private"
    }
}

# PreFormServer.exe location.
$candidates = @()
if ($PreFormDir) { $candidates += $PreFormDir }
$candidates += 'C:\PreFormServer'
$candidates += (Join-Path $env:USERPROFILE '.formlabs-local-mcp')
$candidates += (Join-Path $env:LOCALAPPDATA 'formlabs-local-mcp')
$exe = $null
foreach ($dir in $candidates) {
    if (Test-Path $dir) {
        $hit = Get-ChildItem -Path $dir -Filter PreFormServer.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($hit) { $exe = $hit.FullName; break }
    }
}
if ($exe) {
    $ver = (Get-Item $exe).VersionInfo.ProductVersion
    Pass "PreFormServer.exe found: $exe (version $ver)"
} else {
    Fail "PreFormServer.exe not found. Pass -PreFormDir, or install it (see section 1 of the guide)."
}

# Printer reachable.
if ($PrinterIp) {
    if (Test-Connection -ComputerName $PrinterIp -Count 2 -Quiet) {
        Pass "Printer at $PrinterIp answers ping"
    } else {
        Fail "Printer at $PrinterIp does not answer. Is it awake and on the same network?"
    }
} else {
    Info "Skipped printer check (no -PrinterIp)."
}

# Sleep on AC power.
$sleep = powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE | Select-String 'Current AC Power Setting Index: (0x[0-9a-fA-F]+)'
if ($sleep) {
    $seconds = [Convert]::ToInt32($sleep.Matches[0].Groups[1].Value, 16)
    if ($seconds -eq 0) { Pass 'Sleep on AC power is off' }
    else { Info "Sleep on AC power after $([math]::Round($seconds / 60)) min. Turn it off or lengthen it while sending jobs." }
}

Info 'Check by hand: DHCP reservations for the laptop and the Form 4 on your router.'
if ($failures -eq 0) { Write-Host "`nAll checks passed. Next: .\02-start-preformserver.ps1" -ForegroundColor Green }
else { Write-Host "`n$failures check(s) failed. Fix them, then run this again." -ForegroundColor Red; exit 1 }

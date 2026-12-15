<#
.SYNOPSIS
    Form 4 remote printing setup, troubleshooting: why does ssh time out?

.DESCRIPTION
    Read-only. Runs the laptop-side checks in the order of the guide's
    Troubleshooting section and stops at the first failure with the fix.
    Changes nothing. Admin PowerShell gives the most complete answers.

.EXAMPLE
    .\troubleshoot-ssh.ps1
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
function Pass($msg) { Write-Host "PASS  $msg" -ForegroundColor Green }
function Stop-With($msg, $fix) {
    Write-Host "FAIL  $msg" -ForegroundColor Red
    Write-Host "FIX   $fix"
    exit 1
}

$public = Get-NetConnectionProfile | Where-Object NetworkCategory -eq 'Public'
if ($public) {
    $alias = $public[0].InterfaceAlias
    Stop-With "Network '$alias' is Public, so the SSH firewall rule does not apply." `
        "Admin PowerShell: Set-NetConnectionProfile -InterfaceAlias `"$alias`" -NetworkCategory Private"
}
Pass 'No network is set to Public.'

$svc = Get-Service sshd -ErrorAction SilentlyContinue
if (-not $svc) { Stop-With 'OpenSSH Server is not installed.' 'Run .\03-setup-ssh-server.ps1 in admin PowerShell.' }
if ($svc.Status -ne 'Running') { Stop-With "sshd is $($svc.Status)." 'Admin PowerShell: Start-Service sshd' }
Pass 'sshd is running.'

$rule = Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue
if (-not $rule -or $rule.Enabled -ne 'True') {
    Stop-With 'The OpenSSH firewall rule is missing or disabled.' 'Run .\03-setup-ssh-server.ps1 in admin PowerShell.'
}
if ($rule.Profile -notmatch 'Private|Any') {
    Stop-With "The OpenSSH firewall rule covers '$($rule.Profile)', not Private." `
        'Admin PowerShell: Set-NetFirewallRule -Name OpenSSH-Server-In-TCP -Profile Private'
}
Pass "Firewall rule enabled for profile: $($rule.Profile)."

$listen = Get-NetTCPConnection -LocalPort 22 -State Listen -ErrorAction SilentlyContinue
if (-not $listen) { Stop-With 'Nothing listens on port 22.' 'Admin PowerShell: Restart-Service sshd' }
Pass 'Port 22 is listening.'

$ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' }
Write-Host ''
Write-Host 'The laptop side looks fine. From Ubuntu, test the path to one of these addresses:'
$ips | ForEach-Object { Write-Host "  nc -zv $($_.IPAddress) 22    ($($_.InterfaceAlias))" }
Write-Host 'If nc connects but ssh still fails, the problem is the key or the username (section 3).'

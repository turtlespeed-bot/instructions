<#
.SYNOPSIS
    Form 4 remote printing setup, section 3a: install and start OpenSSH Server.

.DESCRIPTION
    Needs admin PowerShell (right-click PowerShell > Run as administrator).
    Safe to run again. It:
      - installs the OpenSSH Server Windows capability if missing
      - starts sshd and sets it to start automatically
      - makes sure the OpenSSH firewall rule is enabled, limited to the Private profile
      - sets the given network interface to Private (SSH times out on Public)
    Port 44388 is never opened.

.PARAMETER InterfaceAlias
    Network interface to set to Private, as Get-NetConnectionProfile shows it.
    Default: Wi-Fi. Use Ethernet for a wired connection.

.EXAMPLE
    .\03-setup-ssh-server.ps1
.EXAMPLE
    .\03-setup-ssh-server.ps1 -InterfaceAlias Ethernet
#>
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [string]$InterfaceAlias = 'Wi-Fi'
)
$ErrorActionPreference = 'Stop'

$cap = Get-WindowsCapability -Online -Name 'OpenSSH.Server*' | Select-Object -First 1
if ($cap.State -ne 'Installed') {
    Write-Host "Installing $($cap.Name) ..."
    Add-WindowsCapability -Online -Name $cap.Name | Out-Null
} else {
    Write-Host 'OpenSSH Server already installed.'
}

Set-Service -Name sshd -StartupType Automatic
Start-Service sshd
Write-Host "sshd: $((Get-Service sshd).Status), starts automatically."

$rule = Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue
if (-not $rule) {
    New-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -DisplayName 'OpenSSH Server (sshd)' `
        -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 -Profile Private | Out-Null
    Write-Host 'Created firewall rule for port 22, Private profile only.'
} else {
    Set-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -Enabled True -Profile Private
    Write-Host 'Firewall rule for port 22 enabled, Private profile only.'
}

$netProfile = Get-NetConnectionProfile -InterfaceAlias $InterfaceAlias -ErrorAction SilentlyContinue
if (-not $netProfile) {
    Write-Warning "No network named '$InterfaceAlias'. Run Get-NetConnectionProfile and pass -InterfaceAlias."
} elseif ($netProfile.NetworkCategory -ne 'Private') {
    Set-NetConnectionProfile -InterfaceAlias $InterfaceAlias -NetworkCategory Private
    Write-Host "Network '$InterfaceAlias' switched from $($netProfile.NetworkCategory) to Private."
} else {
    Write-Host "Network '$InterfaceAlias' is already Private."
}

$user = (whoami).Split('\')[-1]
# net localgroup works for local and Microsoft accounts alike.
$isAdmin = [bool]((net localgroup administrators) | Where-Object { $_.Trim().Split('\')[-1] -eq $user })
Write-Host ''
Write-Host "SSH username: $user (use this from Ubuntu, not your Ubuntu username)" -ForegroundColor Green
Write-Host "Account type: $(if ($isAdmin) { 'Administrator' } else { 'Standard user' })"
Write-Host 'Next: on Ubuntu run 04-setup-ssh-client.sh to make a key, then here run .\03-install-ssh-key.ps1'

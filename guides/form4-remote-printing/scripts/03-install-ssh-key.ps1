<#
.SYNOPSIS
    Form 4 remote printing setup, section 3b: install the Ubuntu public key.

.DESCRIPTION
    Writes the key to the file sshd reads for this account, as one ASCII line:
      - Administrator account: C:\ProgramData\ssh\administrators_authorized_keys,
        locked down with icacls (otherwise sshd silently ignores it)
      - Standard account: %USERPROFILE%\.ssh\authorized_keys
    Appends the key only if it is not already there. Needs admin PowerShell.

.PARAMETER PublicKey
    The whole one-line contents of ~/.ssh/id_ed25519.pub from Ubuntu, in quotes.

.PARAMETER PublicKeyFile
    Or a path to a copy of that .pub file on the laptop.

.PARAMETER DisablePasswordAuth
    Also set PasswordAuthentication no in sshd_config and restart sshd.
    Only use this after key login from Ubuntu works.

.EXAMPLE
    .\03-install-ssh-key.ps1 -PublicKey "ssh-ed25519 AAAA... you@ubuntu"
.EXAMPLE
    .\03-install-ssh-key.ps1 -DisablePasswordAuth
#>
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [string]$PublicKey,
    [string]$PublicKeyFile,
    [switch]$DisablePasswordAuth
)
$ErrorActionPreference = 'Stop'

if ($PublicKeyFile) { $PublicKey = (Get-Content -Raw $PublicKeyFile) }
if ($PublicKey) {
    $PublicKey = ($PublicKey -replace '\s+', ' ').Trim()
    if ($PublicKey -notmatch '^(ssh-ed25519|ssh-rsa|ecdsa-sha2-\S+) \S+') {
        throw 'That does not look like an SSH public key. Paste the whole line from ~/.ssh/id_ed25519.pub.'
    }

    if (-not (Test-Path 'C:\ProgramData\ssh')) { Start-Service sshd }

    $user = (whoami).Split('\')[-1]
    # net localgroup works for local and Microsoft accounts alike.
    $isAdmin = [bool]((net localgroup administrators) | Where-Object { $_.Trim().Split('\')[-1] -eq $user })

    if ($isAdmin) {
        $keyFile = 'C:\ProgramData\ssh\administrators_authorized_keys'
    } else {
        $sshDir = Join-Path $env:USERPROFILE '.ssh'
        New-Item -ItemType Directory -Force $sshDir | Out-Null
        $keyFile = Join-Path $sshDir 'authorized_keys'
    }

    $existing = @()
    if (Test-Path $keyFile) { $existing = Get-Content $keyFile }
    if ($existing -contains $PublicKey) {
        Write-Host "Key already in $keyFile."
    } else {
        Set-Content -Path $keyFile -Value (@($existing) + $PublicKey) -Encoding ascii
        Write-Host "Key written to $keyFile."
    }

    if ($isAdmin) {
        icacls $keyFile /inheritance:r /grant 'Administrators:F' /grant 'SYSTEM:F' | Out-Null
        Write-Host 'Permissions locked to Administrators and SYSTEM.'
    }
    Write-Host 'Now test from Ubuntu: ssh <user>@<laptop-ip>  (no password prompt expected)' -ForegroundColor Green
}

if ($DisablePasswordAuth) {
    $config = 'C:\ProgramData\ssh\sshd_config'
    $text = Get-Content -Raw $config
    if ($text -match '(?m)^\s*PasswordAuthentication\s+no') {
        Write-Host 'Password login is already off.'
    } else {
        $text = $text -replace '(?m)^\s*#?\s*PasswordAuthentication\s+\S+.*$', 'PasswordAuthentication no'
        if ($text -notmatch '(?m)^PasswordAuthentication no') { $text = "PasswordAuthentication no`r`n" + $text }
        Set-Content -Path $config -Value $text -Encoding ascii
        Restart-Service sshd
        Write-Host 'Password login turned off; sshd restarted. Only keys work now.' -ForegroundColor Green
    }
}

if (-not $PublicKey -and -not $DisablePasswordAuth) {
    throw 'Nothing to do. Pass -PublicKey, -PublicKeyFile or -DisablePasswordAuth (see Get-Help .\03-install-ssh-key.ps1).'
}

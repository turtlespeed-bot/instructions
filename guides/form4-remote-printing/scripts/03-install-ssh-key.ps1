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
    The whole one-line contents of your Ubuntu public key (for example ~/.ssh/id_ed25519.pub), in quotes.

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
        throw 'That does not look like an SSH public key. Paste the whole line from your .pub file on Ubuntu.'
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
    Write-Host "Now test from Ubuntu: ssh $user@<laptop-ip>  (no password prompt expected)" -ForegroundColor Green
    Write-Host "The SSH username is this Windows account name ($user), not your Ubuntu username."
}

if ($DisablePasswordAuth) {
    $config = 'C:\ProgramData\ssh\sshd_config'
    $text = Get-Content -Raw $config
    # The line must be uncommented and ABOVE the first Match block (by default
    # "Match Group administrators"): anything after a Match line only applies
    # inside that match. Remove every PasswordAuthentication line, then put one
    # uncommented line just before the first Match.
    $lines = @(Get-Content $config | Where-Object { $_ -notmatch '^\s*#?\s*PasswordAuthentication\s' })
    $matchAt = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^\s*Match\s') { $matchAt = $i; break } }
    if ($matchAt -ge 0) {
        $before = if ($matchAt -gt 0) { $lines[0..($matchAt - 1)] } else { @() }
        $lines = @($before) + 'PasswordAuthentication no' + '' + @($lines[$matchAt..($lines.Count - 1)])
    } else {
        $lines = @($lines) + 'PasswordAuthentication no'
    }
    Copy-Item $config "$config.bak" -Force
    Set-Content -Path $config -Value $lines -Encoding ascii
    Restart-Service sshd
    Write-Host "Password login turned off (above the Match block); sshd restarted. Backup: $config.bak" -ForegroundColor Green
}

if (-not $PublicKey -and -not $DisablePasswordAuth) {
    throw 'Nothing to do. Pass -PublicKey, -PublicKeyFile or -DisablePasswordAuth (see Get-Help .\03-install-ssh-key.ps1).'
}

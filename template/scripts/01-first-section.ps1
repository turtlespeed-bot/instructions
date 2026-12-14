<#
.SYNOPSIS
    <Guide title>, section 1: <section title>.

.DESCRIPTION
    What it does, in one or two lines. Safe to run again.
    Say whether it needs admin PowerShell (then add #Requires -RunAsAdministrator).

.PARAMETER HostIp
    The other machine's IP address.

.EXAMPLE
    .\01-first-section.ps1 -HostIp <host-ip>
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$HostIp,
    [int]$Port = 1234
)
$ErrorActionPreference = 'Stop'

Write-Host "Doing the thing on ${HostIp}:$Port ..."
# ...
Write-Host 'PASS  done. Next: section 2.' -ForegroundColor Green

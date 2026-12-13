#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Installs applicable Windows and Microsoft product updates.
.DESCRIPTION
    Uses PSWindowsUpdate in Windows PowerShell 5.1. PowerShell 7 launches
    a Windows PowerShell child process to avoid module compatibility issues.
    Updates are accepted automatically; automatic reboot is suppressed.
.NOTES
    Author: MisledGhost
    Version: 1.0.0
    Created by: MisledGhost
.EXAMPLE
    .\WindowsUpdates-Installer.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$Version = '1.0.0'

if ($env:OS -ne 'Windows_NT') {
    throw 'This script requires Windows.'
}

if ($PSVersionTable.PSEdition -eq 'Core') {
    $WindowsPowerShell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $WindowsPowerShell)) {
        throw 'Windows PowerShell 5.1 was not found.'
    }
    & $WindowsPowerShell -NoLogo -NoProfile -File $PSCommandPath
    exit $LASTEXITCODE
}

Write-Host '==================================================' -ForegroundColor Cyan
Write-Host '       WINDOWS AND MICROSOFT UPDATE INSTALLER' -ForegroundColor Cyan
Write-Host "       Version: $Version" -ForegroundColor Cyan
Write-Host '       Developed by MisledGhost' -ForegroundColor Cyan
Write-Host '==================================================' -ForegroundColor Cyan

try {
    if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
        Write-Host 'Installing PSWindowsUpdate from PSGallery...' -ForegroundColor Yellow
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
        }
        Install-Module -Name PSWindowsUpdate -Repository PSGallery -Scope AllUsers -Force -AllowClobber
    }

    Import-Module PSWindowsUpdate -Force
    Get-Command Install-WindowsUpdate, Add-WUServiceManager, Get-WURebootStatus | Out-Null

    Write-Host 'Enabling Microsoft Update...' -ForegroundColor Cyan
    Add-WUServiceManager -MicrosoftUpdate -Confirm:$false | Out-Host

    Write-Host 'Checking for and installing updates...' -ForegroundColor Cyan
    Install-WindowsUpdate -MicrosoftUpdate -AcceptAll -IgnoreReboot -Verbose | Out-Host

    Write-Host 'Checking reboot requirements...' -ForegroundColor Cyan
    $RebootRequired = Get-WURebootStatus -Silent
    if ($RebootRequired) {
        Write-Host 'A restart is required. Schedule a maintenance window.' -ForegroundColor Yellow
    } else {
        Write-Host 'No restart reported as required.' -ForegroundColor Green
    }
    Write-Host 'Update command completed. Review individual update results above.' -ForegroundColor Green
    exit 0
} catch {
    Write-Host "Update process failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

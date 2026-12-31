<#
.SYNOPSIS
    Backs up a folder with robocopy.
.DESCRIPTION
    Copies new and changed files, including subfolders. Replaces older copies
    in the backup, but never deletes extra files from it. Adds the results to
    backup.log, in the same folder as this script. Skips junction points.
.PARAMETER Source
    The folder to back up.
.PARAMETER Destination
    The folder where the backup is stored. It is created if it doesn't exist.
.EXAMPLE
    .\Backup-Folder.ps1 -Source "C:\Documents" -Destination "D:\Backup\Documents" -WhatIf
    Shows what would be copied, without copying anything.
#>

[CmdletBinding(SupportsShouldProcess)]
param (
    [Parameter(Mandatory)]
    [string]$Source,

    [Parameter(Mandatory)]
    [string]$Destination
)
Set-StrictMode -Version Latest

if ($Source.Length -gt 3) { $Source = $Source.TrimEnd('\') }
if ($Destination.Length -gt 3) { $Destination = $Destination.TrimEnd('\') }

if (-not (Test-Path -LiteralPath $Source)) {
    Write-Warning "Source folder not found: $Source"
    return
}
Write-Host "Backing up $Source to $Destination"

$log = Join-Path $PSScriptRoot 'backup.log'
$options = @('/E', '/XJ', '/R:2', '/W:5', "/LOG+:$log", '/TEE')
if ($WhatIfPreference) { $options += '/L' }

robocopy $Source $Destination $options

if ($LASTEXITCODE -ge 8) {
    Write-Warning "The backup had errors. Code: $LASTEXITCODE"
}
else {
    Write-Host "It finished without errors"
}
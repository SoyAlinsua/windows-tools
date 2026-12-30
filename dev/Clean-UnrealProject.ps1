<#
.SYNOPSIS
    Deletes temporary folders from an Unreal Engine project.
.DESCRIPTION
    Deletes the Intermediate and DerivedDataCache folders, which Unreal Engine
    can recreate. Stops if no .uproject file is found or if Unreal Editor is
    running. Shows the size of each folder and asks before deleting it.
.PARAMETER ProjectPath
    The folder that contains the .uproject file.
.PARAMETER IncludeSaved
    Also deletes the Saved folder. 
    Warning: this permanently removes autosaves,
    local settings, logs and save games.
.PARAMETER IncludeBinaries
    Also deletes the Binaries folder, but only if the project has a Source folder.
    Warning: you must rebuild the project afterwards, which needs Visual Studio.
.EXAMPLE
    .\Clean-UnrealProject.ps1 -ProjectPath "D:\Unreal\MyGame" -WhatIf
#>

[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)]
    [string]$ProjectPath,

    [switch]$IncludeSaved,

    [switch]$IncludeBinaries
)

$uproject = Get-ChildItem -LiteralPath $ProjectPath -Filter *.uproject -File -ErrorAction SilentlyContinue
if (-not $uproject) {
    Write-Warning "No .uproject file found in $ProjectPath"
    return
}
Write-Host "Project folder: $ProjectPath"

if (Get-Process -Name UnrealEditor -ErrorAction SilentlyContinue) {
    Write-Warning "Close Unreal Editor first."
    return
}

$names = @('Intermediate', 'DerivedDataCache')
if ($IncludeSaved) { $names += 'Saved' }

if ($IncludeBinaries) {
    $sourcePath = Join-Path $ProjectPath 'Source'
    if (Test-Path -LiteralPath $sourcePath) {
        $names += 'Binaries'
    }
    else {
        Write-Warning "The Binaries folder was skipped because there's no Source folder"
    }
}

$targets = foreach ($name in $names) {
    $path = Join-Path $ProjectPath $name
    
    if (Test-Path -LiteralPath $path) {
        $bytes = (Get-ChildItem -LiteralPath $path -Recurse -File -Force -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum).Sum

        [pscustomobject]@{
            Name   = $name
            Path   = $path
            SizeMB = [math]::Round($bytes / 1MB, 1)
        }
    }
}

if (-not $targets) {
    Write-Host "Nothing to clean."
    return
}
$targets | Format-Table Name, SizeMB

$freed = 0
foreach ($target in $targets) {
    if ($PSCmdlet.ShouldProcess($target.Path, 'Delete folder')) {
        try {
            Remove-Item -LiteralPath $target.Path -Recurse -Force -ErrorAction Stop
            $freed += $target.SizeMB
        }
        catch {
            Write-Warning "Could not delete $($target.Path): $_"
        }
    }
}

if ($WhatIfPreference) {
    $total = ($targets | Measure-Object -Property SizeMB -Sum).Sum
    Write-Host "Would free about $total MB"
}
else {
    Write-Host "Freed about $freed MB"
}
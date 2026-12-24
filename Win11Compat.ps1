# TGF Mouse Tuning Pack - Windows 11 compatibility helpers
# Keeps the original 1:1 MarkC curves, but applies them the way Windows 11 expects.

function Get-DisplayScalePercent {
    if (-not ('TgfDpi' -as [type])) {
        Add-Type @"
using System;
using System.Runtime.InteropServices;
public class TgfDpi {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern uint GetDpiForSystem();
}
"@
    }
    [TgfDpi]::SetProcessDPIAware() | Out-Null
    $dpi = [TgfDpi]::GetDpiForSystem()
    if (-not $dpi -or $dpi -lt 96) { $dpi = 96 }
    return [int][Math]::Round(($dpi / 96.0) * 100)
}

function Get-NearestSupportedScale {
    param([int]$Scale)
    $supported = @(100, 125, 150, 175, 200, 225, 250, 300, 350)
    if ($supported -contains $Scale) { return $Scale }
    $nearest = $supported[0]
    $best = [Math]::Abs($Scale - $nearest)
    foreach ($candidate in $supported) {
        $delta = [Math]::Abs($Scale - $candidate)
        if ($delta -lt $best) {
            $best = $delta
            $nearest = $candidate
        }
    }
    return $nearest
}

function ConvertTo-MouseCurveBytes {
    param([Parameter(Mandatory = $true)][object[]]$Values)
    return [byte[]]($Values | ForEach-Object { [byte]$_ })
}

function Get-MouseFixCurves {
    param([int]$Scale)
    $y = ConvertTo-MouseCurveBytes @(
        0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
        0x00,0x00,0x38,0x00,0x00,0x00,0x00,0x00,
        0x00,0x00,0x70,0x00,0x00,0x00,0x00,0x00,
        0x00,0x00,0xA8,0x00,0x00,0x00,0x00,0x00,
        0x00,0x00,0xE0,0x00,0x00,0x00,0x00,0x00
    )
    switch ($Scale) {
        100 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0xC0,0xCC,0x0C,0x00,0x00,0x00,0x00,0x00,
                0x80,0x99,0x19,0x00,0x00,0x00,0x00,0x00,
                0x40,0x66,0x26,0x00,0x00,0x00,0x00,0x00,
                0x00,0x33,0x33,0x00,0x00,0x00,0x00,0x00
            )
        }
        125 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x10,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x20,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x30,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x40,0x00,0x00,0x00,0x00,0x00
            )
        }
        150 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0x30,0x33,0x13,0x00,0x00,0x00,0x00,0x00,
                0x60,0x66,0x26,0x00,0x00,0x00,0x00,0x00,
                0x90,0x99,0x39,0x00,0x00,0x00,0x00,0x00,
                0xC0,0xCC,0x4C,0x00,0x00,0x00,0x00,0x00
            )
        }
        175 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0x60,0x66,0x16,0x00,0x00,0x00,0x00,0x00,
                0xC0,0xCC,0x2C,0x00,0x00,0x00,0x00,0x00,
                0x20,0x33,0x43,0x00,0x00,0x00,0x00,0x00,
                0x80,0x99,0x59,0x00,0x00,0x00,0x00,0x00
            )
        }
        200 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0x90,0x99,0x19,0x00,0x00,0x00,0x00,0x00,
                0x20,0x33,0x33,0x00,0x00,0x00,0x00,0x00,
                0xB0,0xCC,0x4C,0x00,0x00,0x00,0x00,0x00,
                0x40,0x66,0x66,0x00,0x00,0x00,0x00,0x00
            )
        }
        225 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0xC0,0xCC,0x1C,0x00,0x00,0x00,0x00,0x00,
                0x80,0x99,0x39,0x00,0x00,0x00,0x00,0x00,
                0x40,0x66,0x56,0x00,0x00,0x00,0x00,0x00,
                0x00,0x33,0x73,0x00,0x00,0x00,0x00,0x00
            )
        }
        250 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x20,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x40,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x60,0x00,0x00,0x00,0x00,0x00,
                0x00,0x00,0x80,0x00,0x00,0x00,0x00,0x00
            )
        }
        300 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0x60,0x66,0x26,0x00,0x00,0x00,0x00,0x00,
                0xC0,0xCC,0x4C,0x00,0x00,0x00,0x00,0x00,
                0x20,0x33,0x73,0x00,0x00,0x00,0x00,0x00,
                0x80,0x99,0x99,0x00,0x00,0x00,0x00,0x00
            )
        }
        350 {
            $x = ConvertTo-MouseCurveBytes @(
                0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
                0xC0,0xCC,0x2C,0x00,0x00,0x00,0x00,0x00,
                0x80,0x99,0x59,0x00,0x00,0x00,0x00,0x00,
                0x40,0x66,0x86,0x00,0x00,0x00,0x00,0x00,
                0x00,0x33,0xB3,0x00,0x00,0x00,0x00,0x00
            )
        }
        default {
            throw "Nicht unterstuetzte Skalierung: $Scale"
        }
    }
    return @{ X = $x; Y = $y }
}

function Get-DefaultMouseCurves {
    return @{
        X = ConvertTo-MouseCurveBytes @(
            0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
            0x15,0x6E,0x00,0x00,0x00,0x00,0x00,0x00,
            0x00,0x40,0x01,0x00,0x00,0x00,0x00,0x00,
            0x29,0xDC,0x03,0x00,0x00,0x00,0x00,0x00,
            0x00,0x00,0x28,0x00,0x00,0x00,0x00,0x00
        )
        Y = ConvertTo-MouseCurveBytes @(
            0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,
            0xFD,0x11,0x01,0x00,0x00,0x00,0x00,0x00,
            0x00,0x24,0x04,0x00,0x00,0x00,0x00,0x00,
            0x00,0xFC,0x12,0x00,0x00,0x00,0x00,0x00,
            0x00,0xC0,0xBB,0x01,0x00,0x00,0x00,0x00
        )
    }
}

function Initialize-MouseSpi {
    if (-not ('TgfMouseSpi' -as [type])) {
        Add-Type @"
using System;
using System.Runtime.InteropServices;
public class TgfMouseSpi {
    [DllImport("user32.dll", SetLastError=true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);
    [DllImport("user32.dll", SetLastError=true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, int[] pvParam, uint fWinIni);
}
"@
    }
}

function Apply-MouseSettingsLive {
    param(
        [int]$Sensitivity = 10,
        [int]$Acceleration = 0,
        [int]$Threshold1 = 0,
        [int]$Threshold2 = 0
    )
    Initialize-MouseSpi
    $mouseParams = [int[]]@($Threshold1, $Threshold2, $Acceleration)
    [TgfMouseSpi]::SystemParametersInfo(0x0004, 0, $mouseParams, 3) | Out-Null
    [TgfMouseSpi]::SystemParametersInfo(0x0071, 0, [IntPtr]$Sensitivity, 3) | Out-Null
}

function Set-MouseRegistryValue {
    param(
        [string]$Path,
        [string]$Name,
        $Value,
        [string]$Type = 'String'
    )
    if (-not (Test-Path $Path)) { return }
    New-ItemProperty -Path $Path -Name $Name -Value $Value -PropertyType $Type -Force | Out-Null
}

function Apply-MouseAccelerationFix {
    param(
        [int]$Scale = 0,
        [int]$Sensitivity = 10
    )
    if ($Scale -le 0) { $Scale = Get-DisplayScalePercent }
    $Scale = Get-NearestSupportedScale -Scale $Scale
    $curves = Get-MouseFixCurves -Scale $Scale
    $paths = @(
        'HKCU:\Control Panel\Mouse',
        'Registry::HKEY_USERS\.DEFAULT\Control Panel\Mouse'
    )
    foreach ($path in $paths) {
        Set-MouseRegistryValue -Path $path -Name 'MouseSensitivity' -Value ([string]$Sensitivity) -Type String
        Set-MouseRegistryValue -Path $path -Name 'MouseSpeed' -Value '0' -Type String
        Set-MouseRegistryValue -Path $path -Name 'MouseThreshold1' -Value '0' -Type String
        Set-MouseRegistryValue -Path $path -Name 'MouseThreshold2' -Value '0' -Type String
        Set-MouseRegistryValue -Path $path -Name 'SmoothMouseXCurve' -Value $curves.X -Type Binary
        Set-MouseRegistryValue -Path $path -Name 'SmoothMouseYCurve' -Value $curves.Y -Type Binary
    }
    Apply-MouseSettingsLive -Sensitivity $Sensitivity -Acceleration 0 -Threshold1 0 -Threshold2 0
    Write-Host "Windows-11-Mausfix angewendet: Scale=$Scale Sensitivity=$Sensitivity"
    return $Scale
}

function Reset-MouseAccelerationFix {
    $curves = Get-DefaultMouseCurves
    $paths = @(
        'HKCU:\Control Panel\Mouse',
        'Registry::HKEY_USERS\.DEFAULT\Control Panel\Mouse'
    )
    foreach ($path in $paths) {
        Set-MouseRegistryValue -Path $path -Name 'MouseSpeed' -Value '1' -Type String
        Set-MouseRegistryValue -Path $path -Name 'MouseThreshold1' -Value '6' -Type String
        Set-MouseRegistryValue -Path $path -Name 'MouseThreshold2' -Value '10' -Type String
        Set-MouseRegistryValue -Path $path -Name 'SmoothMouseXCurve' -Value $curves.X -Type Binary
        Set-MouseRegistryValue -Path $path -Name 'SmoothMouseYCurve' -Value $curves.Y -Type Binary
    }
    Apply-MouseSettingsLive -Sensitivity 10 -Acceleration 1 -Threshold1 6 -Threshold2 10
    Write-Host 'Windows-Standard-Mauskurven wiederhergestellt.'
}

function Backup-MouseRegistry {
    param([string]$BackupDir = (Join-Path $env:USERPROFILE 'TGF-Mouse-Backup'))
    New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $out = Join-Path $BackupDir "mouse-$stamp.reg"
    & reg.exe export 'HKCU\Control Panel\Mouse' $out /y | Out-Null
    Write-Host "Maus-Registry gesichert: $out"
    return $out
}

function Get-MouseCurveHex {
    param([byte[]]$Curve)
    if (-not $Curve) { return '' }
    return (($Curve | ForEach-Object { $_.ToString('X2') }) -join '')
}

function Test-MouseFixActive {
    $mouse = Get-ItemProperty 'HKCU:\Control Panel\Mouse'
    $scale = Get-NearestSupportedScale -Scale (Get-DisplayScalePercent)
    $expected = Get-MouseFixCurves -Scale $scale
    return ((Get-MouseCurveHex $mouse.SmoothMouseXCurve) -eq (Get-MouseCurveHex $expected.X))
}

function Get-MouseSettingsSnapshot {
    $mouse = Get-ItemProperty 'HKCU:\Control Panel\Mouse'
    return [pscustomobject]@{
        MouseSensitivity  = [string]$mouse.MouseSensitivity
        MouseSpeed        = [string]$mouse.MouseSpeed
        MouseThreshold1   = [string]$mouse.MouseThreshold1
        MouseThreshold2   = [string]$mouse.MouseThreshold2
        SmoothMouseXCurve = [byte[]]$mouse.SmoothMouseXCurve
        SmoothMouseYCurve = [byte[]]$mouse.SmoothMouseYCurve
        WheelScrollLines  = [string](Get-ItemProperty 'HKCU:\Control Panel\Desktop').WheelScrollLines
    }
}

function Restore-MouseSettingsSnapshot {
    param($Snapshot)
    if (-not $Snapshot) { return }
    $path = 'HKCU:\Control Panel\Mouse'
    Set-MouseRegistryValue -Path $path -Name 'MouseSensitivity' -Value $Snapshot.MouseSensitivity -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseSpeed' -Value $Snapshot.MouseSpeed -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseThreshold1' -Value $Snapshot.MouseThreshold1 -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseThreshold2' -Value $Snapshot.MouseThreshold2 -Type String
    Set-MouseRegistryValue -Path $path -Name 'SmoothMouseXCurve' -Value $Snapshot.SmoothMouseXCurve -Type Binary
    Set-MouseRegistryValue -Path $path -Name 'SmoothMouseYCurve' -Value $Snapshot.SmoothMouseYCurve -Type Binary
    Apply-MouseSettingsLive -Sensitivity ([int]$Snapshot.MouseSensitivity) -Acceleration ([int]$Snapshot.MouseSpeed) -Threshold1 ([int]$Snapshot.MouseThreshold1) -Threshold2 ([int]$Snapshot.MouseThreshold2)
}

function Enable-MouseFixTestMode {
    param([int]$Scale = 0)
    if ($Scale -le 0) { $Scale = Get-DisplayScalePercent }
    $Scale = Get-NearestSupportedScale -Scale $Scale
    $curves = Get-MouseFixCurves -Scale $Scale
    $path = 'HKCU:\Control Panel\Mouse'
    Set-MouseRegistryValue -Path $path -Name 'SmoothMouseXCurve' -Value $curves.X -Type Binary
    Set-MouseRegistryValue -Path $path -Name 'SmoothMouseYCurve' -Value $curves.Y -Type Binary
    # Windows 11 laedt SmoothMouseX/YCurve erst nach dem Abmelden neu.
    # Der sofort sichtbare Win11-Fix ist deshalb Beschleunigung aus.
    Set-MouseRegistryValue -Path $path -Name 'MouseSpeed' -Value '0' -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseThreshold1' -Value '0' -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseThreshold2' -Value '0' -Type String
    $sens = [int](Get-ItemProperty $path).MouseSensitivity
    Apply-MouseSettingsLive -Sensitivity $sens -Acceleration 0 -Threshold1 0 -Threshold2 0
}

function Disable-MouseFixTestMode {
    $curves = Get-DefaultMouseCurves
    $path = 'HKCU:\Control Panel\Mouse'
    Set-MouseRegistryValue -Path $path -Name 'SmoothMouseXCurve' -Value $curves.X -Type Binary
    Set-MouseRegistryValue -Path $path -Name 'SmoothMouseYCurve' -Value $curves.Y -Type Binary
    Set-MouseRegistryValue -Path $path -Name 'MouseSpeed' -Value '1' -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseThreshold1' -Value '6' -Type String
    Set-MouseRegistryValue -Path $path -Name 'MouseThreshold2' -Value '10' -Type String
    $sens = [int](Get-ItemProperty $path).MouseSensitivity
    Apply-MouseSettingsLive -Sensitivity $sens -Acceleration 1 -Threshold1 6 -Threshold2 10
}

function New-MouseRestorePoint {
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction Stop
    } catch {
        Write-Host "Systemwiederherstellung konnte nicht aktiviert werden: $($_.Exception.Message)"
    }
    try {
        Checkpoint-Computer -Description "TGF_Mouse_Tuning_Pack_Win11-$(Get-Date -Format 'yyyyMMdd-HHmmss')" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
        Write-Host 'Wiederherstellungspunkt erstellt.'
        return $true
    } catch {
        Write-Host "Wiederherstellungspunkt nicht erstellt: $($_.Exception.Message)"
        return $false
    }
}

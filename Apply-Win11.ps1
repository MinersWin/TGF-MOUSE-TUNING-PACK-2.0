# Non-interactive Windows 11 apply path for TGF Mouse Tuning Pack 2.0
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Win11Compat.ps1')

$backup = Backup-MouseRegistry
Write-Host "Backup: $backup"
$scale = Apply-MouseAccelerationFix
$mouse = Get-ItemProperty 'HKCU:\Control Panel\Mouse'
Write-Host ("MouseSpeed={0} Threshold1={1} Threshold2={2} Sensitivity={3} Scale={4}" -f $mouse.MouseSpeed, $mouse.MouseThreshold1, $mouse.MouseThreshold2, $mouse.MouseSensitivity, $scale)
Write-Host ('XCurve=' + (($mouse.SmoothMouseXCurve | ForEach-Object { $_.ToString('X2') }) -join ' '))
Write-Host ('YCurve=' + (($mouse.SmoothMouseYCurve | ForEach-Object { $_.ToString('X2') }) -join ' '))

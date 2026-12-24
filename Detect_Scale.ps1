. (Join-Path $PSScriptRoot 'Win11Compat.ps1')
$Scale = Get-DisplayScalePercent
$Nearest = Get-NearestSupportedScale -Scale $Scale
Write-Output "Scale: $Scale"
Write-Output "NearestSupported: $Nearest"

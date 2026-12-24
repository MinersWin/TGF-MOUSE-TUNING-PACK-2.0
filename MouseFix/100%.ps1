. (Join-Path (Split-Path $PSScriptRoot -Parent) 'Win11Compat.ps1')
Apply-MouseAccelerationFix -Scale 100 | Out-Null

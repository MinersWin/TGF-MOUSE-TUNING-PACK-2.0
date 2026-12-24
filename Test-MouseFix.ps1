# TGF Mouse Tuning Pack - Prueffenster mit messbarem Unterschied
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'Win11Compat.ps1')
. (Join-Path $PSScriptRoot 'RawMouse.ps1')

$script:Snapshot = Get-MouseSettingsSnapshot
$script:FixOn = $false
$script:Measuring = $null
$script:CursorDist = 0
$script:LastCursor = $null
$script:SlowCursor = $null
$script:FastCursor = $null
$script:SlowRaw = $null
$script:FastRaw = $null
$script:Raw = New-Object TgfRawMouse

function Format-Measure {
    param($Cursor, $Raw)
    if ($null -eq $Cursor) { return 'noch nicht gemessen' }
    return ('Zeiger {0} px   |   Maus {1} Counts' -f [int]$Cursor, [int]$Raw)
}

function Update-Result {
    $script:SlowLabel.Text = 'Langsam: ' + (Format-Measure $script:SlowCursor $script:SlowRaw)
    $script:FastLabel.Text = 'Schnell:  ' + (Format-Measure $script:FastCursor $script:FastRaw)
    if ($null -eq $script:SlowCursor -or $null -eq $script:FastCursor -or $script:SlowRaw -le 0 -or $script:FastRaw -le 0) {
        $script:ResultLabel.Text = 'Miss zuerst langsam, dann schnell. Die Handbewegung soll beide Male gleich weit sein.'
        $script:ResultLabel.ForeColor = [System.Drawing.Color]::FromArgb(60, 60, 60)
        return
    }
    $slowRatio = $script:SlowCursor / [Math]::Max($script:SlowRaw, 1)
    $fastRatio = $script:FastCursor / [Math]::Max($script:FastRaw, 1)
    $factor = $fastRatio / [Math]::Max($slowRatio, 0.001)
    if ($factor -ge 1.20) {
        $script:ResultLabel.Text = ('Unterschied sichtbar: schnell war {0:N2}x staerker als langsam. Windows-Beschleunigung ist aktiv.' -f $factor)
        $script:ResultLabel.ForeColor = [System.Drawing.Color]::FromArgb(170, 40, 40)
    } else {
        $script:ResultLabel.Text = ('Kaum Unterschied: Faktor {0:N2}x. Die Maus reagiert linear / 1:1.' -f $factor)
        $script:ResultLabel.ForeColor = [System.Drawing.Color]::FromArgb(20, 120, 40)
    }
}

function Set-StatusUi {
    if ($script:FixOn) {
        $script:StatusLabel.Text = 'FIX AN  -  Windows-11-Fix, Beschleunigung aus'
        $script:StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(20, 120, 40)
        $script:BtnOn.Enabled = $false
        $script:BtnOff.Enabled = $true
    } else {
        $script:StatusLabel.Text = 'FIX AUS  -  Windows-Beschleunigung'
        $script:StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(170, 40, 40)
        $script:BtnOn.Enabled = $true
        $script:BtnOff.Enabled = $false
    }
}

function Reset-Measures {
    $script:SlowCursor = $null
    $script:FastCursor = $null
    $script:SlowRaw = $null
    $script:FastRaw = $null
    $script:Measuring = $null
    $script:CursorDist = 0
    $script:LastCursor = $null
    $script:Raw.Reset()
    Update-Result
}

function Apply-TestState {
    param([bool]$On)
    $wheel = [string](Get-ItemProperty 'HKCU:\Control Panel\Desktop').WheelScrollLines
    if ($On) { Enable-MouseFixTestMode } else { Disable-MouseFixTestMode }
    if ($wheel) { Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name WheelScrollLines -Value $wheel }
    $script:FixOn = $On
    Reset-Measures
    Set-StatusUi
}

function Start-Measure {
    param([string]$Mode)
    $script:Measuring = $Mode
    $script:CursorDist = 0
    $script:LastCursor = [System.Windows.Forms.Cursor]::Position
    $script:Raw.Reset()
    $script:MeasureLabel.Text = if ($Mode -eq 'slow') { 'Messung laeuft: LANGSAM dieselbe Strecke schieben.' } else { 'Messung laeuft: SCHNELL dieselbe Strecke schieben.' }
}

function Stop-Measure {
    if (-not $script:Measuring) { return }
    $raw = [Math]::Max($script:Raw.Distance(), 1)
    if ($script:Measuring -eq 'slow') {
        $script:SlowCursor = [int]$script:CursorDist
        $script:SlowRaw = $raw
    } else {
        $script:FastCursor = [int]$script:CursorDist
        $script:FastRaw = $raw
    }
    $script:Measuring = $null
    $script:MeasureLabel.Text = 'Messung gespeichert.'
    Update-Result
}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'TGF Maus Tuning Pack - Prueffenster'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object System.Drawing.Size(860, 580)
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 246, 248)
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$form.KeyPreview = $true

$script:StatusLabel = New-Object System.Windows.Forms.Label
$script:StatusLabel.Location = New-Object System.Drawing.Point(20, 16)
$script:StatusLabel.Size = New-Object System.Drawing.Size(820, 34)
$script:StatusLabel.Font = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($script:StatusLabel)

$hint = New-Object System.Windows.Forms.Label
$hint.Location = New-Object System.Drawing.Point(22, 54)
$hint.Size = New-Object System.Drawing.Size(820, 86)
$hint.Text = "Unterschied siehst du nicht an der Spur, sondern an den Zahlen.`r`nFix aus: schnelle Bewegung kommt weiter. Fix an: langsam und schnell bleiben gleich.`r`n1. Fix an oder aus waehlen.`r`n2. Langsam messen: gleiche Handstrecke langsam schieben, dann Messung stoppen.`r`n3. Schnell messen: dieselbe Handstrecke schnell schieben, dann Messung stoppen."
$form.Controls.Add($hint)

$script:BtnOn = New-Object System.Windows.Forms.Button
$script:BtnOn.Text = 'Fix an'
$script:BtnOn.Location = New-Object System.Drawing.Point(22, 148)
$script:BtnOn.Size = New-Object System.Drawing.Size(120, 38)
$script:BtnOn.BackColor = [System.Drawing.Color]::FromArgb(46, 160, 67)
$script:BtnOn.ForeColor = [System.Drawing.Color]::White
$script:BtnOn.FlatStyle = 'Flat'
$script:BtnOn.Add_Click({ Apply-TestState -On $true })
$form.Controls.Add($script:BtnOn)

$script:BtnOff = New-Object System.Windows.Forms.Button
$script:BtnOff.Text = 'Fix aus'
$script:BtnOff.Location = New-Object System.Drawing.Point(154, 148)
$script:BtnOff.Size = New-Object System.Drawing.Size(120, 38)
$script:BtnOff.BackColor = [System.Drawing.Color]::FromArgb(200, 70, 70)
$script:BtnOff.ForeColor = [System.Drawing.Color]::White
$script:BtnOff.FlatStyle = 'Flat'
$script:BtnOff.Add_Click({ Apply-TestState -On $false })
$form.Controls.Add($script:BtnOff)

$btnSlow = New-Object System.Windows.Forms.Button
$btnSlow.Text = 'Langsam messen'
$btnSlow.Location = New-Object System.Drawing.Point(286, 148)
$btnSlow.Size = New-Object System.Drawing.Size(150, 38)
$btnSlow.Add_Click({ Start-Measure 'slow' })
$form.Controls.Add($btnSlow)

$btnFast = New-Object System.Windows.Forms.Button
$btnFast.Text = 'Schnell messen'
$btnFast.Location = New-Object System.Drawing.Point(448, 148)
$btnFast.Size = New-Object System.Drawing.Size(150, 38)
$btnFast.Add_Click({ Start-Measure 'fast' })
$form.Controls.Add($btnFast)

$btnStop = New-Object System.Windows.Forms.Button
$btnStop.Text = 'Messung stoppen'
$btnStop.Location = New-Object System.Drawing.Point(610, 148)
$btnStop.Size = New-Object System.Drawing.Size(150, 38)
$btnStop.Add_Click({ Stop-Measure })
$form.Controls.Add($btnStop)

$script:MeasureLabel = New-Object System.Windows.Forms.Label
$script:MeasureLabel.Location = New-Object System.Drawing.Point(22, 200)
$script:MeasureLabel.Size = New-Object System.Drawing.Size(810, 24)
$script:MeasureLabel.Text = 'Noch keine Messung.'
$form.Controls.Add($script:MeasureLabel)

$script:SlowLabel = New-Object System.Windows.Forms.Label
$script:SlowLabel.Location = New-Object System.Drawing.Point(22, 236)
$script:SlowLabel.Size = New-Object System.Drawing.Size(810, 28)
$script:SlowLabel.Font = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($script:SlowLabel)

$script:FastLabel = New-Object System.Windows.Forms.Label
$script:FastLabel.Location = New-Object System.Drawing.Point(22, 268)
$script:FastLabel.Size = New-Object System.Drawing.Size(810, 28)
$script:FastLabel.Font = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($script:FastLabel)

$script:ResultLabel = New-Object System.Windows.Forms.Label
$script:ResultLabel.Location = New-Object System.Drawing.Point(22, 312)
$script:ResultLabel.Size = New-Object System.Drawing.Size(810, 50)
$script:ResultLabel.Font = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($script:ResultLabel)

$script:Pad = New-Object System.Windows.Forms.Panel
$script:Pad.Location = New-Object System.Drawing.Point(22, 372)
$script:Pad.Size = New-Object System.Drawing.Size(816, 150)
$script:Pad.BackColor = [System.Drawing.Color]::White
$script:Pad.BorderStyle = 'FixedSingle'
$form.Controls.Add($script:Pad)

$padHint = New-Object System.Windows.Forms.Label
$padHint.Text = 'Maus hier oder irgendwo auf dem Bildschirm bewegen. Wichtig ist nur die gleiche Handstrecke.'
$padHint.Location = New-Object System.Drawing.Point(22, 532)
$padHint.Size = New-Object System.Drawing.Size(810, 28)
$form.Controls.Add($padHint)

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 16
$timer.Add_Tick({
    if (-not $script:Measuring) { return }
    $now = [System.Windows.Forms.Cursor]::Position
    if ($script:LastCursor) {
        $dx = $now.X - $script:LastCursor.X
        $dy = $now.Y - $script:LastCursor.Y
        $script:CursorDist += [Math]::Sqrt(($dx * $dx) + ($dy * $dy))
    }
    $script:LastCursor = $now
    $script:MeasureLabel.Text = ('Messung laeuft: Zeiger {0} px | Maus {1} Counts' -f [int]$script:CursorDist, $script:Raw.Distance())
})

$form.Add_Shown({
    $script:Raw.Start($form.Handle)
    $timer.Start()
    Apply-TestState -On $true
})

$form.Add_FormClosed({
    $timer.Stop()
    Restore-MouseSettingsSnapshot -Snapshot $script:Snapshot
})

Update-Result
[void]$form.ShowDialog()

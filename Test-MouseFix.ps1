# TGF Mouse Tuning Pack - Prueffenster fuer Fix an/aus
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
. (Join-Path $PSScriptRoot 'Win11Compat.ps1')

$script:Snapshot = Get-MouseSettingsSnapshot
$script:FixOn = $false
$script:LastPoint = $null
$script:LastTime = $null
$script:Trail = New-Object System.Collections.Generic.List[object]

function Set-StatusUi {
    if ($script:FixOn) {
        $script:StatusLabel.Text = 'FIX AN  -  1:1 Kurve'
        $script:StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(20, 120, 40)
        $script:HintLabel.Text = "Langsam und schnell dieselbe Strecke fahren.`r`nDer Zeiger sollte gleich weit kommen, egal wie schnell du bist.`r`nZum Vergleichen bleibt die Windows-Beschleunigung eingeschaltet."
        $script:BtnOn.Enabled = $false
        $script:BtnOff.Enabled = $true
    } else {
        $script:StatusLabel.Text = 'FIX AUS  -  Windows-Beschleunigung'
        $script:StatusLabel.ForeColor = [System.Drawing.Color]::FromArgb(170, 40, 40)
        $script:HintLabel.Text = "Langsam und schnell dieselbe Strecke fahren.`r`nSchnell sollte der Zeiger weiter springen als langsam.`r`nZum Vergleichen bleibt die Windows-Beschleunigung eingeschaltet."
        $script:BtnOn.Enabled = $true
        $script:BtnOff.Enabled = $false
    }
}

function Apply-TestState {
    param([bool]$On)
    $wheel = [string](Get-ItemProperty 'HKCU:\Control Panel\Desktop').WheelScrollLines
    if ($On) { Enable-MouseFixTestMode } else { Disable-MouseFixTestMode }
    if ($wheel) { Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name WheelScrollLines -Value $wheel }
    $script:FixOn = $On
    $script:Trail.Clear()
    $script:LastPoint = $null
    $script:Pad.Invalidate()
    Set-StatusUi
}

$form = New-Object System.Windows.Forms.Form
$form.Text = 'TGF Maus Tuning Pack - Prüffenster'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object System.Drawing.Size(860, 620)
$form.MinimumSize = New-Object System.Drawing.Size(760, 540)
$form.BackColor = [System.Drawing.Color]::FromArgb(245, 246, 248)
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)

$script:StatusLabel = New-Object System.Windows.Forms.Label
$script:StatusLabel.Location = New-Object System.Drawing.Point(20, 16)
$script:StatusLabel.Size = New-Object System.Drawing.Size(820, 34)
$script:StatusLabel.Font = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($script:StatusLabel)

$script:HintLabel = New-Object System.Windows.Forms.Label
$script:HintLabel.Location = New-Object System.Drawing.Point(22, 54)
$script:HintLabel.Size = New-Object System.Drawing.Size(820, 48)
$form.Controls.Add($script:HintLabel)

$script:BtnOn = New-Object System.Windows.Forms.Button
$script:BtnOn.Text = 'Fix an'
$script:BtnOn.Location = New-Object System.Drawing.Point(22, 110)
$script:BtnOn.Size = New-Object System.Drawing.Size(140, 40)
$script:BtnOn.BackColor = [System.Drawing.Color]::FromArgb(46, 160, 67)
$script:BtnOn.ForeColor = [System.Drawing.Color]::White
$script:BtnOn.FlatStyle = 'Flat'
$script:BtnOn.Add_Click({ Apply-TestState -On $true })
$form.Controls.Add($script:BtnOn)

$script:BtnOff = New-Object System.Windows.Forms.Button
$script:BtnOff.Text = 'Fix aus'
$script:BtnOff.Location = New-Object System.Drawing.Point(174, 110)
$script:BtnOff.Size = New-Object System.Drawing.Size(140, 40)
$script:BtnOff.BackColor = [System.Drawing.Color]::FromArgb(200, 70, 70)
$script:BtnOff.ForeColor = [System.Drawing.Color]::White
$script:BtnOff.FlatStyle = 'Flat'
$script:BtnOff.Add_Click({ Apply-TestState -On $false })
$form.Controls.Add($script:BtnOff)

$btnClear = New-Object System.Windows.Forms.Button
$btnClear.Text = 'Spur löschen'
$btnClear.Location = New-Object System.Drawing.Point(326, 110)
$btnClear.Size = New-Object System.Drawing.Size(140, 40)
$btnClear.Add_Click({
    $script:Trail.Clear()
    $script:LastPoint = $null
    $script:Pad.Invalidate()
})
$form.Controls.Add($btnClear)

$btnKeep = New-Object System.Windows.Forms.Button
$btnKeep.Text = 'Zustand behalten'
$btnKeep.Location = New-Object System.Drawing.Point(478, 110)
$btnKeep.Size = New-Object System.Drawing.Size(170, 40)
$btnKeep.Add_Click({
    $script:Snapshot = Get-MouseSettingsSnapshot
    [System.Windows.Forms.MessageBox]::Show('Der aktuelle Testzustand bleibt nach dem Schließen erhalten.', 'Prüffenster', 'OK', 'Info') | Out-Null
})
$form.Controls.Add($btnKeep)

$script:SpeedLabel = New-Object System.Windows.Forms.Label
$script:SpeedLabel.Location = New-Object System.Drawing.Point(660, 118)
$script:SpeedLabel.Size = New-Object System.Drawing.Size(180, 28)
$script:SpeedLabel.Text = 'Tempo: -'
$form.Controls.Add($script:SpeedLabel)

$script:Pad = New-Object System.Windows.Forms.Panel
$script:Pad.Location = New-Object System.Drawing.Point(22, 168)
$script:Pad.Size = New-Object System.Drawing.Size(816, 400)
$script:Pad.Anchor = 'Top,Bottom,Left,Right'
$script:Pad.BackColor = [System.Drawing.Color]::White
$script:Pad.BorderStyle = 'FixedSingle'
$form.Controls.Add($script:Pad)

$padHint = New-Object System.Windows.Forms.Label
$padHint.Text = 'Hier die Maus bewegen. Gruen = langsam, Rot = schnell.'
$padHint.Location = New-Object System.Drawing.Point(22, 576)
$padHint.Size = New-Object System.Drawing.Size(600, 28)
$padHint.Anchor = 'Bottom,Left'
$form.Controls.Add($padHint)

$script:Pad.Add_MouseMove({
    param($sender, $e)
    $now = [Diagnostics.Stopwatch]::GetTimestamp()
    $pt = New-Object System.Drawing.Point($e.X, $e.Y)
    $speed = 0.0
    if ($script:LastPoint -and $script:LastTime) {
        $dx = $pt.X - $script:LastPoint.X
        $dy = $pt.Y - $script:LastPoint.Y
        $dist = [Math]::Sqrt(($dx * $dx) + ($dy * $dy))
        $dt = ($now - $script:LastTime) / [Diagnostics.Stopwatch]::Frequency
        if ($dt -gt 0) { $speed = $dist / $dt }
        $color = if ($speed -lt 400) {
            [System.Drawing.Color]::FromArgb(46, 160, 67)
        } elseif ($speed -lt 1200) {
            [System.Drawing.Color]::FromArgb(230, 160, 20)
        } else {
            [System.Drawing.Color]::FromArgb(200, 70, 70)
        }
        $script:Trail.Add([pscustomobject]@{ From = $script:LastPoint; To = $pt; Color = $color })
        if ($script:Trail.Count -gt 2500) { $script:Trail.RemoveAt(0) }
        $script:SpeedLabel.Text = ('Tempo: {0:N0}' -f $speed)
        $script:Pad.Invalidate()
    }
    $script:LastPoint = $pt
    $script:LastTime = $now
})

$script:Pad.Add_Paint({
    param($sender, $e)
    $e.Graphics.SmoothingMode = 'AntiAlias'
    foreach ($seg in $script:Trail) {
        $pen = New-Object System.Drawing.Pen($seg.Color, 2)
        $e.Graphics.DrawLine($pen, $seg.From, $seg.To)
        $pen.Dispose()
    }
    $midY = [int]($script:Pad.ClientSize.Height / 2)
    $guide = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(210, 214, 220), 1)
    $guide.DashStyle = 'Dash'
    $e.Graphics.DrawLine($guide, 20, $midY, $script:Pad.ClientSize.Width - 20, $midY)
    $guide.Dispose()
})

$form.Add_Shown({
    Apply-TestState -On $true
})

$form.Add_FormClosed({
    Restore-MouseSettingsSnapshot -Snapshot $script:Snapshot
})

[void]$form.ShowDialog()

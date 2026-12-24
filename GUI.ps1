#Created by MinersWin
#TGF Mouse Tuning Pack 2.0
#https://tuning-pack.de
#04.09.2020
Add-Type -AssemblyName System.Windows.Forms
. (Join-Path $PSScriptRoot 'GUI.designer.ps1')
. (Join-Path $PSScriptRoot 'Win11Compat.ps1')

function DetectScaleAddType{
 # Windows 11: DPI awareness + GetDpiForSystem, siehe Win11Compat.ps1
}
###################################################################################
#Set Global Variables
$LabelMain.Text = "TGF Mouse Tuning Pack 2.0"
$LabelCreator.Text = "by MinersWin"
$FormMousePack.Text = "TGF Mouse Tuning Pack 2.0"

$CheckBoxRegBackup.Checked = $true
$CheckBoxRestorePoint.Checked = $true
$CheckBoxMouseAccelerationFix.Checked = $true

#Detect Monitor Scale
function Detect_Scale{
 $Scale = Get-NearestSupportedScale -Scale (Get-DisplayScalePercent)
 Write-Output "Scale: $($Scale)"
 switch($Scale){
    100 {$RadioButton100.Checked = $true}
    125 {$RadioButton125.Checked = $true}
    150 {$RadioButton150.Checked = $true}
    175 {$RadioButton175.Checked = $true}
    200 {$RadioButton200.Checked = $true}
    225 {$RadioButton225.Checked = $true}
    250 {$RadioButton250.Checked = $true}
    300 {$RadioButton300.Checked = $true}
    350 {$RadioButton350.Checked = $true}
    default {$RadioButton100.Checked = $true}
  }
}

$MouseSpeed = Get-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseSensitivity
$TrackBarMouseSensitivity.Value = $MouseSpeed.MouseSensitivity

###################################################################################
#Buttons

#LogoButton
$PictureBox1.Add_Click({About})

#CloseButton
$ButtonExit.Add_Click{($FormMousePack.Close())}

#Detect Scale
$ButtonDetect.Add_Click{(Detect_Scale)}

#Language Buttons
$ButtonGerman.Add_Click{(German)}
$ButtonEnglish.Add_Click{(English)}

#Help Button
$ButtonHelp.Add_Click{
 Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File', (Join-Path $PSScriptRoot 'Test-MouseFix.ps1'))
}

$LabelMain.Add_Click{
  $AdvancedYoN = [System.Windows.Forms.MessageBox]::Show("Go to Advanced Settings?","TGF Mouse Tuning Pack 2.0","YesNO")
  if ($AdvancedYoN -eq "Yes"){
    ./Advanced/Advanced.ps1
  }
}

#Make Tweaks
$ButtonLetsGo.Add_Click{

    #Create RecoveryPoint
 if ($CheckBoxRestorePoint.Checked){
 New-MouseRestorePoint | Out-Null
 }
 if ($CheckBoxRegBackup.Checked){
 $backupPath = Backup-MouseRegistry
 if ($Language -eq "de-DE"){
 [System.Windows.Forms.MessageBox]::Show("Die Maus-Registry wurde gesichert unter:`n$backupPath","TGF Mouse Tuning Pack 2.0 by MinersWin",'OK','Info') | Out-Null
 } else {
 [System.Windows.Forms.MessageBox]::Show("The mouse registry was backed up to:`n$backupPath","TGF Mouse Tuning Pack 2.0 by MinersWin",'OK','Info') | Out-Null
 }
 }

  if ($CheckBoxMouseAccelerationFix.Checked){

    if ($RadioButton100.Checked){$Scale = 100}elseif($RadioButton125.Checked){$Scale = 125}elseif($RadioButton150.Checked){$Scale = 150}elseif($RadioButton175.Checked){$Scale = 175}elseif($RadioButton200.Checked){$Scale = 200}elseif($RadioButton225.Checked){$Scale = 225}elseif($RadioButton250.Checked){$Scale = 250}elseif($RadioButton300.Checked){$Scale = 300}elseif($RadioButton350.Checked){$Scale = 350}else{$Scale = 100}

    switch($Scale){
      100 {Acceleration_100}
      125 {Acceleration_125}
      150 {Acceleration_150}
      175 {Acceleration_175}
      200 {Acceleration_200}
      225 {Acceleration_225}
      250 {Acceleration_250}
      300 {Acceleration_300}
      350 {Acceleration_350}
      default {Acceleration_Default}
    }
  }
  [int]$Speed=$TrackBarMouseSensitivity.Value
  $MethodDefinition = @"
    [DllImport("user32.dll", EntryPoint = "SystemParametersInfo")]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, uint pvParam, uint fWinIni);
"@
  $User32Set = Add-Type -MemberDefinition $MethodDefinition -Name "User32Set" -Namespace Win32Functions -PassThru
 $User32Set::SystemParametersInfo(0x0071,0,$Speed,0) | Out-Null
 Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name MouseSensitivity -Value $Speed
 Apply-MouseSettingsLive -Sensitivity $Speed -Acceleration 0 -Threshold1 0 -Threshold2 0
}


#About Button
function About {
  # About Form Objects
  $aboutForm          = New-Object System.Windows.Forms.Form
  $aboutFormExit      = New-Object System.Windows.Forms.Button
  $aboutFormImage     = New-Object System.Windows.Forms.PictureBox
  $aboutFormNameLabel = New-Object System.Windows.Forms.Label
  $aboutFormText      = New-Object System.Windows.Forms.Label
  # About Form
  $aboutForm.AcceptButton  = $aboutFormExit
  $aboutForm.CancelButton  = $aboutFormExit
  $aboutForm.ClientSize    = "350, 110"
  $aboutForm.ControlBox    = $false
  $aboutForm.ShowInTaskBar = $false
  $aboutForm.StartPosition = "CenterParent"
  $aboutForm.Text          = "Mouse Tuning Pack 2.0"
  $aboutForm.Add_Load($aboutForm_Load)
  # About PictureBox
  $icon = [System.Drawing.Bitmap]::FromFile('.\Images\favicon.ico')
  $aboutFormImage.Image    = $icon
  $aboutFormImage.Location = "35, 15"
  $aboutFormImage.Size     = "64, 64"
  $aboutFormImage.SizeMode = "StretchImage"
  $aboutForm.Controls.Add($aboutFormImage)
  # About Name Label
  $aboutFormNameLabel.Font     = New-Object Drawing.Font("Microsoft Sans Serif", 9, [System.Drawing.FontStyle]::Bold)
  $aboutFormNameLabel.Location = "110, 20"
  $aboutFormNameLabel.Size     = "200, 18"
  $aboutFormNameLabel.Text     = "Mouse Tuning Pack 2.0"
  $aboutForm.Controls.Add($aboutFormNameLabel)
  # About Text Label
  $aboutFormText.Location = "100, 40"
  $aboutFormText.Size     = "300, 30"
  $aboutFormText.Text     = "          Created by MinersWin `n`r https://www.thegeekfreaks.de"
  $aboutFormText.Add_Click{(explorer https://thegeekfreaks.de)}
  $aboutForm.Controls.Add($aboutFormText)
  # About Exit Button
  $aboutFormExit.Location = "135, 70"
  $aboutFormExit.Text     = "OK"
  $aboutForm.Controls.Add($aboutFormExit)
  [void]$aboutForm.ShowDialog()
} # End About

################################################################################################
#Languages

#German
function German{
  $LabelMain.Text = "TGF Maus Tuning Pack 2.0"
  $LabelCreator.Text = "von Minerswin"

  $CheckBoxMouseAccelerationFix.Text = "Mausbeschleunigungs Fix"
  $ButtonExit.Text = "Beenden"
  $ButtonDetect.Text = "Erkennen"

  $CheckBoxRestorePoint.Text = "Wiederherstellungspunkt"
  $CheckBoxRegBackup.Text = "Registry Backup"
  $CheckBoxSnap.Text = "Snappe auf Standart Knöpfe"
  $CheckBoxMouseSwap.Text = "Mausbuttons tauschen"
  [System.Windows.Forms.MessageBox]::Show("Deutsches Sprachpacket ausgewählt.","TGF Maus Tuning Pack 2.0","OK","Info")
  $Language = "de-DE"
}

#English
function English{
  $LabelMain.Text = "TGF Mouse Tuning Pack 2.0"
  $LabelCreator.Text = "by MinersWin"

  $CheckBoxMouseAccelerationFix.Text = "Mouse Acceleration Fix"
  $ButtonExit.Text = "Exit"
  $ButtonDetect.Text = "Detect"

  $CheckBoxRestorePoint.Text = "System Restore Point"
  $CheckBoxRegBackup.Text = "Registry Backup"
  [System.Windows.Forms.MessageBox]::Show("English Languagepack has been applied.","TGF Mouse Tuning Pack 2.0","OK","Info")
  $Language = "en-EN"
}

################################################################################################
#Actual Mouse Acceleration Fix
function Acceleration_Default{
 Reset-MouseAccelerationFix
 Write-Host "Default Acceleration"
}
function Acceleration_100{
 Apply-MouseAccelerationFix -Scale 100 | Out-Null
 Write-Host "100% Monitor Scale Acceleration"
}
function Acceleration_125{
 Apply-MouseAccelerationFix -Scale 125 | Out-Null
 Write-Host "125% Monitor Scale Acceleration"
}
function Acceleration_150{
 Apply-MouseAccelerationFix -Scale 150 | Out-Null
 Write-Host "150% Monitor Scale Acceleration"
}
function Acceleration_175{
 Apply-MouseAccelerationFix -Scale 175 | Out-Null
 Write-Host "175% Monitor Scale Acceleration"
}
function Acceleration_200{
 Apply-MouseAccelerationFix -Scale 200 | Out-Null
 Write-Host "200% Monitor Scale Acceleration"
}
function Acceleration_225{
 Apply-MouseAccelerationFix -Scale 225 | Out-Null
 Write-Host "225% Monitor Scale Acceleration"
}
function Acceleration_250{
 Apply-MouseAccelerationFix -Scale 250 | Out-Null
 Write-Host "250% Monitor Scale Acceleration"
}
function Acceleration_300{
 Apply-MouseAccelerationFix -Scale 300 | Out-Null
 Write-Host "300% Monitor Scale Acceleration"
}
function Acceleration_350{
 Apply-MouseAccelerationFix -Scale 350 | Out-Null
 Write-Host "350% Monitor Scale Acceleration"
}

DetectScaleAddType
Detect_Scale
$FormMousePack.ShowDialog()
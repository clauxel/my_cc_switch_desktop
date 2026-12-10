$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force evidence, release-assets | Out-Null
$msi = @(Get-ChildItem source/src-tauri/target/release/bundle/msi/*.msi)
if ($msi.Count -ne 1) { throw 'Expected one MSI' }
$installer = New-Object -ComObject WindowsInstaller.Installer
$db = $installer.GetType().InvokeMember('OpenDatabase','InvokeMethod',$null,$installer,@($msi[0].FullName,0))
$view = $db.GetType().InvokeMember('OpenView','InvokeMethod',$null,$db,@('SELECT `Value` FROM `Property` WHERE `Property`=''REBOOT'''))
$view.GetType().InvokeMember('Execute','InvokeMethod',$null,$view,$null) | Out-Null
$record = $view.GetType().InvokeMember('Fetch','InvokeMethod',$null,$view,$null)
$reboot = $record.GetType().InvokeMember('StringData','GetProperty',$null,$record,1)
if ($reboot -ne 'ReallySuppress') { throw 'Installer must suppress automatic reboots' }
$installDir = Join-Path $env:LOCALAPPDATA 'CCSwitchSmoke'
$log = Join-Path (Get-Location) 'evidence/install.log'
$install = Start-Process msiexec.exe -ArgumentList @('/i', "`"$($msi[0].FullName)`"", '/qn', '/norestart', "INSTALLDIR=`"$installDir`"", '/L*v', "`"$log`"") -Wait -PassThru
if ($install.ExitCode -ne 0) { throw "MSI installation failed: $($install.ExitCode)" }
$exe = @(Get-ChildItem $installDir -Filter cc-switch.exe -Recurse)
if ($exe.Count -ne 1) { throw 'Installed executable missing' }
foreach ($name in @('LICENSE', 'DISTRIBUTION.md')) {
  $installed = Join-Path $installDir $name
  if (-not (Test-Path $installed)) { throw "Installed distribution document missing: $name" }
  if ((Get-FileHash $installed -Algorithm SHA256).Hash -ne (Get-FileHash (Join-Path 'source' $name) -Algorithm SHA256).Hash) { throw "Installed document hash mismatch: $name" }
}
$app = $null
try {
  $app = Start-Process $exe[0].FullName -PassThru
  $visible = $false
  for ($i=0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 2
    $app.Refresh()
    if ($app.HasExited) { throw "Installed application exited: $($app.ExitCode)" }
    if ($app.MainWindowHandle -ne 0) { $visible=$true; break }
  }
  if (-not $visible) { throw 'Application window did not appear' }
  Start-Sleep -Seconds 10
  $app.Refresh()
  if ($app.HasExited -or -not $app.Responding) { throw 'Application did not remain responsive' }
  python scripts/verify-database.py
  if ($LASTEXITCODE -ne 0) { throw 'Database verification failed' }
  Add-Type -AssemblyName System.Windows.Forms
  Add-Type -AssemblyName System.Drawing
  $bounds=[System.Windows.Forms.SystemInformation]::VirtualScreen
  $bitmap=New-Object System.Drawing.Bitmap $bounds.Width,$bounds.Height
  $graphics=[System.Drawing.Graphics]::FromImage($bitmap)
  $graphics.CopyFromScreen($bounds.Location,[System.Drawing.Point]::Empty,$bounds.Size)
  $bitmap.Save((Join-Path (Get-Location) 'evidence/window.png'))
  $graphics.Dispose(); $bitmap.Dispose()
  @{platform='windows-x64';installed=$true;windowVisible=$visible;responsive=$app.Responding;reboot=$reboot} | ConvertTo-Json | Set-Content evidence/smoke.json
} finally {
  if ($app -and -not $app.HasExited) { Stop-Process -Id $app.Id -Force }
  $uninstall=Start-Process msiexec.exe -ArgumentList @('/x',"`"$($msi[0].FullName)`"",'/qn','/norestart') -Wait -PassThru
  if ($uninstall.ExitCode -ne 0) { throw "MSI uninstall failed: $($uninstall.ExitCode)" }
}
if (Test-Path $exe[0].FullName) { throw 'Uninstall left the executable behind' }
Copy-Item $msi[0].FullName release-assets/CC-Switch-4.0.52-Windows-x64.msi

$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'DigitalfoxPT\NanaZipUpdater'
$null = New-Item -ItemType Directory -Force -Path $root
$target = Join-Path $root 'Update-NanaZip.ps1'
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Update-NanaZip.ps1') -Destination $target -Force
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$name = "DigitalfoxPT-NanaZip-Update-$sid"
$exe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$action = New-ScheduledTaskAction -Execute $exe -Argument ('-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy RemoteSigned -File "' + $target + '"')
$trigger = New-ScheduledTaskTrigger -Daily -At '18:30'
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -MultipleInstances IgnoreNew
$user = New-ScheduledTaskPrincipal -UserId $sid -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Settings $settings -Principal $user -Description 'Check stable DigitalfoxPT/NanaZip releases daily and install verified MSIX updates.' -Force | Out-Null
Start-ScheduledTask -TaskName $name

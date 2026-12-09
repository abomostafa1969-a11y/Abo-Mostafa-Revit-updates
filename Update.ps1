# Abo Mostafa Revit - standalone updater (works whatever version is installed) + automatic updates on this PC
# First time:  Win+R ->  powershell -ep bypass -c "[Net.ServicePointManager]::SecurityProtocol=3072; irm https://raw.githubusercontent.com/abomostafa1969-a11y/Abo-Mostafa-Revit-updates/main/Update.ps1 | iex"
# That installs the newest version now AND a Windows task that checks the site every week (silent) and installs new versions.
param([switch]$Silent)
[Net.ServicePointManager]::SecurityProtocol = 3072
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$base = 'https://raw.githubusercontent.com/abomostafa1969-a11y/Abo-Mostafa-Revit-updates/main'
$pub = '<RSAKeyValue><Modulus>200eEVJIsrW0Z2HvTiofmNka/u8CpaOHlp1rqA1o1BkeEDfKJIn81iz6emF0iq3f63hjesi5Ls1eMkCX6Too/jiDMUuyNFymyDekHZXZr+UGj82ZHiWroAEcq47EfNr0ZoYOxmC6ykqiCnAY6veYciZzD8HlKWWAwhTtWWQRk4tRcrRnyoHi/T/xO5zfbp8Edb8DpJtm4LIiRwymf0zWRUFirqIhaFLm7DfijAK+H4XXkNspCPAcfwLELFxdSmJ0ycIXOHoB8HRs4QLknqfQe1hFKR/4Wde+TisAj5wVvGGvxKIpMGEFLXh4UaSnV0Huo6Z5tnjTn2nQGy48bBkHAQ==</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>'
$home2 = Join-Path $env:LOCALAPPDATA 'AboMostafaRevit'
$log = Join-Path $home2 'auto-update-log.txt'
function Say($m, $c = 'Gray') { $l = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $m; try { Add-Content $log $l } catch { }; if (-not $Silent) { Write-Host $m -ForegroundColor $c } }
New-Item -ItemType Directory -Force $home2 | Out-Null
try {
  if (-not $Silent) {
    # automatic updates: keep a copy of this script and a task that runs it silently every week
    $me = Join-Path $home2 'AutoUpdate.ps1'
    Invoke-WebRequest "$base/Update.ps1?t=$(Get-Random)" -OutFile $me -UseBasicParsing
    $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $me + '" -Silent')
    $trg = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At 10am
    $set = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    try { Register-ScheduledTask -TaskName 'AboMostafaRevit AutoUpdate' -Action $act -Trigger $trg -Settings $set -Force | Out-Null; Say 'automatic updates ON (every Sunday 10:00 - or at the next start if the PC was off)' 'Green' }
    catch { Say ('could not create the automatic update task: ' + $_.Exception.Message) 'Yellow' }
  }
  $ver = [version](([string](Invoke-RestMethod "$base/version.txt?t=$(Get-Random)" -UseBasicParsing)).Trim())
  $cur = [version]'0.0.0'
  foreach ($y in 2025..2030) {
    $f = Join-Path $env:APPDATA "Autodesk\Revit\Addins\$y\AboMostafaRevit\AboMostafaRevit.dll"
    if (Test-Path $f) { try { $v = [version](Get-Item $f).VersionInfo.FileVersion; $v = [version]('{0}.{1}.{2}' -f $v.Major, $v.Minor, [math]::Max($v.Build, 0)); if ($v -gt $cur) { $cur = $v } } catch { } }
  }
  if ($ver -le $cur) { Say "up to date ($cur)" 'Green' }
  else {
    Say "Abo Mostafa Revit $ver (installed $cur) - downloading about 90 MB, please wait..." 'Cyan'
    $tmp = Join-Path $env:TEMP "amr-update-$ver"
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    New-Item -ItemType Directory $tmp | Out-Null
    $zip = Join-Path $tmp 'Abo-Mostafa-Revit.zip'
    Invoke-WebRequest "$base/Abo-Mostafa-Revit.zip?t=$(Get-Random)" -OutFile $zip -UseBasicParsing
    $sig = ([string](Invoke-RestMethod "$base/Abo-Mostafa-Revit.zip.sig?t=$(Get-Random)" -UseBasicParsing)).Trim()
    $rsa = New-Object System.Security.Cryptography.RSACryptoServiceProvider
    $rsa.FromXmlString($pub)
    if (-not $rsa.VerifyData([IO.File]::ReadAllBytes($zip), 'SHA256', [Convert]::FromBase64String($sig))) { throw 'signature check failed - not installed' }
    Say 'signature OK - installing...' 'Green'
    Expand-Archive $zip (Join-Path $tmp 'pkg') -Force
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $tmp 'pkg\install.ps1') | Out-Null
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    Say "installed Abo Mostafa Revit $ver - it loads the next time Revit opens" 'Green'
    if ($Silent) { try { Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show("Abo Mostafa Revit $ver installed. It loads the next time Revit opens.", 'Abo Mostafa Revit') | Out-Null } catch { } }
  }
} catch { Say ('UPDATE FAILED: ' + $_.Exception.Message) 'Red' }
if (-not $Silent) { Read-Host 'Press Enter to close' }

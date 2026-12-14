# Abo Mostafa Revit - Mostafa: install the newest version from mostafa/ (zip in parts, owner signature checked)
[Net.ServicePointManager]::SecurityProtocol = 3072
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$base = 'https://raw.githubusercontent.com/abomostafa1969-a11y/Abo-Mostafa-Revit-updates/main/mostafa'
$pub = '<RSAKeyValue><Modulus>200eEVJIsrW0Z2HvTiofmNka/u8CpaOHlp1rqA1o1BkeEDfKJIn81iz6emF0iq3f63hjesi5Ls1eMkCX6Too/jiDMUuyNFymyDekHZXZr+UGj82ZHiWroAEcq47EfNr0ZoYOxmC6ykqiCnAY6veYciZzD8HlKWWAwhTtWWQRk4tRcrRnyoHi/T/xO5zfbp8Edb8DpJtm4LIiRwymf0zWRUFirqIhaFLm7DfijAK+H4XXkNspCPAcfwLELFxdSmJ0ycIXOHoB8HRs4QLknqfQe1hFKR/4Wde+TisAj5wVvGGvxKIpMGEFLXh4UaSnV0Huo6Z5tnjTn2nQGy48bBkHAQ==</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>'
try {
  $ver = ([string](Invoke-RestMethod "$base/version.txt?t=$(Get-Random)" -UseBasicParsing)).Trim()
  $n = [int](([string](Invoke-RestMethod "$base/parts.txt?t=$(Get-Random)" -UseBasicParsing)).Trim())
  Write-Host "Abo Mostafa Revit $ver - downloading about 125 MB ($n parts), please wait..." -ForegroundColor Cyan
  $tmp = Join-Path $env:TEMP "amr-awad-$ver"; if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }; New-Item -ItemType Directory $tmp | Out-Null
  $zip = Join-Path $tmp 'Abo-Mostafa-Revit.zip'; $out = [IO.File]::Create($zip)
  for ($i = 1; $i -le $n; $i++) { $p = Join-Path $tmp "p$i"; Invoke-WebRequest "$base/Abo-Mostafa-Revit.zip.$i`?t=$(Get-Random)" -OutFile $p -UseBasicParsing; $b = [IO.File]::ReadAllBytes($p); $out.Write($b, 0, $b.Length); Write-Host "  part $i / $n" }
  $out.Close()
  $sig = ([string](Invoke-RestMethod "$base/Abo-Mostafa-Revit.zip.sig?t=$(Get-Random)" -UseBasicParsing)).Trim()
  $rsa = New-Object System.Security.Cryptography.RSACryptoServiceProvider; $rsa.FromXmlString($pub)
  if (-not $rsa.VerifyData([IO.File]::ReadAllBytes($zip), 'SHA256', [Convert]::FromBase64String($sig))) { throw 'signature check failed - not installed' }
  Write-Host 'signature OK - installing (close Revit first)...' -ForegroundColor Green
  Expand-Archive $zip (Join-Path $tmp 'pkg') -Force
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $tmp 'pkg\install.ps1')
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
  Write-Host "installed Abo Mostafa Revit $ver - it loads the next time Revit opens" -ForegroundColor Green
} catch { Write-Host ('FAILED: ' + $_.Exception.Message) -ForegroundColor Red }
Read-Host 'Press Enter to close'

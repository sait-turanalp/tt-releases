# End-to-end lifecycle on a clean Windows box. Fails loudly on the first broken step.
$ErrorActionPreference = 'Stop'
$tt = Join-Path $HOME '.tt'
$vbs = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup\tt.vbs'
function Check($ok, $what) { if ($ok) { Write-Host "PASS $what" } else { Write-Host "FAIL $what"; exit 1 } }

./tt.exe version; Check ($LASTEXITCODE -eq 0) 'binary runs'
./tt.exe tani; Check ($LASTEXITCODE -eq 0) 'doctor: X reachable + browser (Edge) drivable'

# Fake session (dry): enough to exercise install/autostart without a real account.
New-Item -ItemType Directory -Force $tt | Out-Null
$key = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('auth_token=x;ct0=y;twid=u%3D44196397;'))
Set-Content (Join-Path $tt 'config.json') ('{"apiKey":"' + $key + '","me":"test","dry":true,"accounts":[{"handle":"nasa","id":"11348282"}]}')

./tt.exe baslat; Check ($LASTEXITCODE -eq 0) 'baslat'
Start-Sleep 6
Check (Test-Path (Join-Path $tt 'bin\tt.exe')) 'binary copied to ~/.tt/bin'
Check (Test-Path $vbs) 'startup launcher present'
Check (([Environment]::GetEnvironmentVariable('Path', 'User')) -like '*\.tt\bin*') 'user PATH updated'
$daemon = [int](Get-Content (Join-Path $tt 'run.pid'))
$p = Get-Process -Id $daemon -ErrorAction SilentlyContinue
Check ($null -ne $p) "background process alive (pid $daemon)"
Check ($p.MainWindowHandle -eq 0) 'no visible window'

& (Join-Path $tt 'bin\tt.exe') durum
& (Join-Path $tt 'bin\tt.exe') baslat; Start-Sleep 3
Check (@(Get-Process tt -ErrorAction SilentlyContinue).Count -eq 1) 'second start does not double-run'

& (Join-Path $tt 'bin\tt.exe') durdur; Start-Sleep 2
Check (-not (Test-Path $vbs)) 'stop removes autostart'
Check ($null -eq (Get-Process -Id $daemon -ErrorAction SilentlyContinue)) 'stop kills process'

# Bad session must stop cleanly with a clear note, not loop.
$job = Start-Process (Join-Path $tt 'bin\tt.exe') -ArgumentList 'run', '--fast' -PassThru -NoNewWindow
$exited = $job.WaitForExit(60000)
Check $exited 'bad session: process exits by itself'
$st = Get-Content (Join-Path $tt 'state.json') -Raw
Check ($st -match 'tt kur') 'bad session: status tells user to log in again'

./tt.exe kaldir
Check (-not (Test-Path (Join-Path $tt 'config.json'))) 'uninstall removes data'
Check (-not (([Environment]::GetEnvironmentVariable('Path', 'User')) -like '*\.tt\bin*')) 'uninstall cleans PATH'
Write-Host 'ALL PASS'

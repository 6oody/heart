# End-to-end test on a clean, disposable Windows machine (GitHub Actions):
# install, start, search service, Home key, uninstall. Never run it on a PC
# where Heart is in use: it installs and removes the real thing.
param($Setup,$Out='.')
if(-not $env:GITHUB_ACTIONS){ throw 'This test removes Heart from the PC it runs on. Only for CI.' }
$ErrorActionPreference='Stop'; $script:bad=0
function Check($name,$ok){ if($ok){ "ok    $name" }else{ "::error::FAIL $name"; $script:bad++ } }
# Start-Process -Wait would also wait for Heart itself, which setup starts.
function Run($file,$arguments){ $p=Start-Process $file $arguments -PassThru; $h=$p.Handle; if($p.WaitForExit(180000)){ $p.ExitCode }else{ $p.Kill(); 'timeout' } }
function Wait-For($seconds,[scriptblock]$test){ $sw=[Diagnostics.Stopwatch]::StartNew(); while($sw.Elapsed.TotalSeconds -lt $seconds){ if(& $test){ return $true }; Start-Sleep -Milliseconds 250 }; $false }
$dir="$env:LOCALAPPDATA\Programs\Heart"; $exe="$dir\heart.exe"; $key='HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Heart'
$c=Run $Setup '--install --quiet'; Check "setup exit code $c" ($c -eq 0)
Check 'heart.exe in place' (Test-Path $exe)
Check 'running from its folder' (Wait-For 15 { Get-Process heart -ErrorAction SilentlyContinue | Where-Object Path -eq $exe })
Check 'Start menu shortcut' (Test-Path "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Heart.lnk")
Check 'starts at login' ((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').Heart -like "*$exe*--background*")
Check 'listed in installed apps' ((Get-ItemProperty $key).DisplayName -eq 'Heart')
# Search service
$c=Run $exe '--install-service'; Check "service setup exit code $c" ($c -eq 0)
$svc=Get-CimInstance Win32_Service -Filter "Name='HeartIndexer'"; Check 'service runs from Program Files' ($svc.State -eq 'Running' -and $svc.PathName -eq "`"$env:ProgramFiles\Heart\heart-indexer.exe`" --service")
$acl=(icacls "$env:ProgramFiles\Heart\index") -join ' '; Check 'index private to SYSTEM and administrators' ($acl -notmatch 'Users|Everyone')
Check 'index ready' (Wait-For 240 { (Get-Content "$env:ProgramFiles\Heart\indexer.log" -ErrorAction SilentlyContinue) -match '^\d+ C:\\ ready' })
"::notice::index: $((Get-Content "$env:ProgramFiles\Heart\indexer.log") -join ' / ')"
function Find($q){ $o=[IO.Path]::GetTempFileName(); $r=Start-Process $exe "pipe-test $q" -PassThru -RedirectStandardOutput $o; [void]$r.WaitForExit(15000); $t=(Get-Content $o -Raw); Remove-Item $o; if($t -match 'hits=(\d+)'){ [int]$matches[1] }else{ -1 } }
Check 'finds notepad.exe' ((Find 'notepad.exe') -gt 0)
$new="C:\heart-e2e-marker-$PID.txt"; 'x' | Out-File $new
Check 'finds a new file' (Wait-For 30 { (Find "heart-e2e-marker-$PID") -eq 1 })
Rename-Item $new "heart-e2e-renamed-$PID.txt"
Check 'follows a rename' (Wait-For 30 { (Find "heart-e2e-renamed-$PID") -eq 1 -and (Find "heart-e2e-marker-$PID") -eq 0 })
Remove-Item "C:\heart-e2e-renamed-$PID.txt"
Check 'forgets a deleted file' (Wait-For 30 { (Find "heart-e2e-renamed-$PID") -eq 0 })
Check 'the Home key helper runs in the signed-in session' (Wait-For 45 { @(Get-Process heart-indexer | Where-Object SessionId -ne 0).Count -eq 1 })
"::notice::this session: $((Get-Process -Id $PID).SessionId) explorer: $((Get-Process explorer -ErrorAction SilentlyContinue | ForEach-Object SessionId) -join ',') task: $((schtasks /query /tn "Heart Home key" /fo csv /nh) -join ' ')"
"::notice::sessions: $((Get-Process heart-indexer | ForEach-Object { "$($_.SessionId):$([math]::Round($_.PrivateMemorySize64/1MB,1))MB" }) -join ' ')"
# Hard links: one file, several names
$l="C:\heart-e2e-links-$PID"; New-Item -ItemType Directory "$l\a","$l\b" -Force | Out-Null; 'x' | Out-File "$l\a\linkone-$PID.txt"
cmd /c mklink /H "$l\b\linktwo-$PID.txt" "$l\a\linkone-$PID.txt" | Out-Null
Check 'finds both names of a hard-linked file' (Wait-For 30 { (Find "linkone-$PID") -eq 1 -and (Find "linktwo-$PID") -eq 1 })
Rename-Item "$l\b\linktwo-$PID.txt" "linkthree-$PID.txt"
Check 'follows a rename of one link' (Wait-For 30 { (Find "linkone-$PID") -eq 1 -and (Find "linkthree-$PID") -eq 1 -and (Find "linktwo-$PID") -eq 0 })
Remove-Item "$l\a\linkone-$PID.txt"
Check 'forgets one link and keeps the other' (Wait-For 30 { (Find "linkone-$PID") -eq 0 -and (Find "linkthree-$PID") -eq 1 })
Remove-Item $l -Recurse; Check 'forgets the last one' (Wait-For 30 { (Find "linkthree-$PID") -eq 0 })
"::notice::links: $(((Get-Content "$env:ProgramFiles\Heart\indexer.log") -match 'links:' | Select-Object -Last 14) -join ' / ')"
$both=@(fsutil hardlink list C:\Windows\System32\notepad.exe).Count; "::notice::names of notepad.exe on disk $both, found $(Find 'notepad.exe')"
# Home, through Windows and the real hook
$t=(& "$PSScriptRoot\home.ps1" $exe $Out) -join "`n"; $t; "::notice::$($t -replace '\r?\n',' / ')"
Check 'Home opens and closes, 4 of 4' ($t -match 'Home opens/closes' -and $t -notmatch 'FAIL' -and $t -match 'alive=True')
# The installed Heart itself. It ignores simulated keys in its hook, so this
# press reaches it the way keys typed over administrator programs do.
$w=Get-Process heart | Where-Object Path -eq $exe | Select-Object -First 1
. "$PSScriptRoot\away.ps1"; $hw=[K]::FindWindow('HeartWindow','Heart')
[K]::keybd_event(0x24,0x47,1,[UIntPtr]::Zero); [K]::keybd_event(0x24,0x47,3,[UIntPtr]::Zero)
Check 'Home opens the installed Heart' (Wait-For 3 { [K]::IsWindowVisible($hw) }); Start-Sleep 1
[K]::keybd_event(0x24,0x47,1,[UIntPtr]::Zero); [K]::keybd_event(0x24,0x47,3,[UIntPtr]::Zero)
Check 'and closes it' (Wait-For 3 { -not [K]::IsWindowVisible($hw) })
# Update of an installed copy by running setup again
$c=Run $Setup '--install --quiet'; Check "setup over an installed copy, exit $c" ($c -eq 0)
Check 'exactly one Heart runs' (Wait-For 15 { @(Get-Process heart -ErrorAction SilentlyContinue).Count -eq 1 })
# Uninstall
$c=Run $exe '--uninstall --quiet'; Check "uninstall exit code $c" ($c -eq 0)
Check 'program folder gone' (Wait-For 60 { -not (Test-Path $dir) })
Check 'service gone' (Wait-For 30 { -not (Get-Service HeartIndexer -ErrorAction SilentlyContinue) })
Check 'helper task gone' (-not (Get-ScheduledTask 'Heart Home key' -ErrorAction SilentlyContinue))
Check 'service files gone' (Wait-For 10 { -not (Test-Path "$env:ProgramFiles\Heart") })
Check 'shortcut gone' (-not (Test-Path "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Heart.lnk"))
Check 'login entry gone' (-not (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run').Heart)
Check 'not listed any more' (-not (Test-Path $key))
Check 'no Heart process left' (-not (Get-Process heart,heart-indexer -ErrorAction SilentlyContinue))
# Uninstall while Heart is still starting: nothing may stay behind.
foreach($delay in 0,150,400,900){
  $c=Run $Setup '--install --quiet'; Start-Sleep -Milliseconds $delay; $d=Run $exe '--uninstall --quiet'
  Check "uninstall $delay ms after setup ($c, $d)" ($c -eq 0 -and $d -eq 0 -and (Wait-For 60 { -not (Test-Path $dir) }) -and -not (Get-Process heart -ErrorAction SilentlyContinue))
}
"$script:bad failed"; if($script:bad){ exit 1 }

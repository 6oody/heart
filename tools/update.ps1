# Updates the installed, running Heart through its own settings page and checks
# the result: update.ps1 <heart.exe> <expected version> [-ClearRecents]
param($Exe,$Expect,[switch]$ClearRecents)
Add-Type 'using System;using System.Runtime.InteropServices; public class U{
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(string c,string t);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);}'
function Send($m,$w){ [void][U]::PostMessage($script:h,$m,[IntPtr]$w,[IntPtr]0); Start-Sleep -Milliseconds 40 }
function Type-Text($t){ foreach($c in $t.ToCharArray()){ Send 0x102 ([int]$c) } }
function Open-Settings{ Send 0x8002 0; Start-Sleep -Milliseconds 500; Type-Text 'heart settings'; Start-Sleep -Milliseconds 400; Send 0x100 13; Start-Sleep -Milliseconds 400 }
$h=[U]::FindWindow('HeartWindow','Heart'); $id=(Get-Process heart | Where-Object Path -eq $Exe).Id; $was=(Get-FileHash $Exe).Hash
"before: pid=$id $($was.Substring(0,12))"
if($ClearRecents){ Open-Settings; Type-Text 'clear'; Start-Sleep -Milliseconds 300; Send 0x100 13; Start-Sleep -Milliseconds 300; Send 0x100 27; Send 0x100 27; Start-Sleep 1 }
Open-Settings; Type-Text 'software'; Start-Sleep -Milliseconds 300; Send 0x100 13   # Check Now
Start-Sleep 5; Send 0x100 13                                                        # Install
$sw=[Diagnostics.Stopwatch]::StartNew(); while($sw.Elapsed.TotalSeconds -lt 60 -and (Get-FileHash $Exe -ErrorAction SilentlyContinue).Hash -eq $was){ Start-Sleep -Milliseconds 500 }
Start-Sleep 5; $now=(Get-FileHash $Exe).Hash; $p=Get-Process heart -ErrorAction SilentlyContinue | Where-Object Path -eq $Exe
"after:  pid=$($p.Id) $($now.Substring(0,12)) in $([int]$sw.Elapsed.TotalSeconds) s; running one copy: $(@($p).Count -eq 1); restarted: $($p.Id -ne $id)"
$sum=(Invoke-WebRequest "https://github.com/6oody/heart/releases/download/v$Expect/SHA256SUMS.txt" -UseBasicParsing).Content; if($sum -is [byte[]]){ $sum=[Text.Encoding]::UTF8.GetString($sum) }
"is the published $Expect build: $($sum -match $now.ToLower())"
"left over: $((Get-ChildItem (Split-Path $Exe) -Filter 'heart.exe.*').Name -join ', ')"

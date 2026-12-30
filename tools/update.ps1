# Self-update test on a separate copy, never on the installed Heart:
# update.ps1 <older heart.exe> <test folder> <expected version>
param($Old,$Dir,$Expect)
Add-Type 'using System;using System.Runtime.InteropServices; public class U{
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(string c,string t);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);}'
New-Item -ItemType Directory -Force $Dir | Out-Null; $exe="$Dir\heart.exe"; Copy-Item $Old $exe -Force; $was=(Get-FileHash $exe).Hash
$p=Start-Process $exe -ArgumentList '--trial --background' -PassThru -WindowStyle Hidden; Start-Sleep 4; $h=[U]::FindWindow('HeartTrial','Heart')
function Send($m,$w){ [void][U]::PostMessage($h,$m,[IntPtr]$w,[IntPtr]0); Start-Sleep -Milliseconds 40 }
function Type-Text($t){ foreach($c in $t.ToCharArray()){ Send 0x102 ([int]$c) } }
Send 0x8002 0; Start-Sleep -Milliseconds 500; Type-Text 'heart settings'; Start-Sleep -Milliseconds 400; Send 0x100 13; Start-Sleep -Milliseconds 500
Type-Text 'software'; Start-Sleep -Milliseconds 300; Send 0x100 13; Start-Sleep 5; Send 0x100 13   # Check Now, then Install
$sw=[Diagnostics.Stopwatch]::StartNew(); while($sw.Elapsed.TotalSeconds -lt 60 -and (Get-FileHash $exe -ErrorAction SilentlyContinue).Hash -eq $was){ Start-Sleep -Milliseconds 250 }
Start-Sleep 3; $now=(Get-FileHash $exe).Hash
$sum=(Invoke-WebRequest "https://github.com/6oody/heart/releases/download/v$Expect/SHA256SUMS.txt" -UseBasicParsing).Content; if($sum -is [byte[]]){ $sum=[Text.Encoding]::UTF8.GetString($sum) }
"replaced in $([int]$sw.Elapsed.TotalSeconds) s: $($now -ne $was); is the published $Expect build: $($sum -match $now.ToLower()); old process ended: $($p.HasExited)"
$t=Start-Process $exe 'selftest' -PassThru; [void]$t.WaitForExit(30000); "new copy runs: exit $($t.ExitCode)"
if(-not $p.HasExited){ Stop-Process -Id $p.Id }

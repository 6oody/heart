# Opens Character Map from a trial Heart: does the panel close at once and it come to the front?
param($Exe)
Add-Type 'using System;using System.Runtime.InteropServices; public class L{
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(string c,string t);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")]public static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
[DllImport("user32.dll")]public static extern void keybd_event(byte vk,byte scan,uint flags,UIntPtr extra);}'
$old=@(Get-Process charmap -ErrorAction SilentlyContinue).Id
$p=Start-Process $Exe -ArgumentList '--trial --background --hook' -PassThru -WindowStyle Hidden; Start-Sleep 4; $h=[L]::FindWindow('HeartTrial','Heart')
[L]::keybd_event(0x24,0x47,1,[UIntPtr]::Zero); [L]::keybd_event(0x24,0x47,3,[UIntPtr]::Zero); Start-Sleep -Milliseconds 900
foreach($c in 'character map'.ToCharArray()){ [void][L]::PostMessage($h,0x102,[IntPtr][int]$c,[IntPtr]0) }; Start-Sleep -Milliseconds 700
$sw=[Diagnostics.Stopwatch]::StartNew(); [void][L]::PostMessage($h,0x100,[IntPtr]13,[IntPtr]0)
while([L]::IsWindowVisible($h) -and $sw.ElapsedMilliseconds -lt 5000){ Start-Sleep -Milliseconds 2 }; "panel closed after $($sw.ElapsedMilliseconds) ms"
$n=$null; while(-not $n -and $sw.ElapsedMilliseconds -lt 8000){ $n=Get-Process charmap -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin $old }; Start-Sleep -Milliseconds 50 }
[uint32]$f=0; while($n -and $f -ne $n.Id -and $sw.ElapsedMilliseconds -lt 6000){ [void][L]::GetWindowThreadProcessId([L]::GetForegroundWindow(),[ref]$f); Start-Sleep -Milliseconds 20 }; $at=$sw.ElapsedMilliseconds; Start-Sleep -Milliseconds 500; [void][L]::GetWindowThreadProcessId([L]::GetForegroundWindow(),[ref]$f)
"character map started=$([bool]$n) in front=$($n -and $f -eq $n.Id) after $at ms"; if($n){ Stop-Process -Id $n.Id }; "alive=$(-not $p.HasExited)"; if(-not $p.HasExited){ Stop-Process -Id $p.Id }

# Pictures of the actions menu in a trial instance:
# actions.ps1 <exe> <picture folder>
param($Exe,$Out='.')
Add-Type -AssemblyName System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices; public class K{
[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")]public static extern void keybd_event(byte vk,byte scan,uint flags,UIntPtr extra);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(string c,string t);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r); public struct R{public int L,T,Rt,B;}}'
[void][K]::SetProcessDPIAware()
$p=Start-Process $Exe -ArgumentList '--trial --background --hook' -PassThru -WindowStyle Hidden -RedirectStandardError "$Out\home-err.txt"
Start-Sleep 3; $h=[K]::FindWindow('HeartTrial','Heart')
function Press-Home{ [K]::keybd_event(0x24,0x47,1,[UIntPtr]::Zero); Start-Sleep -Milliseconds 40; [K]::keybd_event(0x24,0x47,3,[UIntPtr]::Zero) }
function Wait-Shown($want){ $sw=[Diagnostics.Stopwatch]::StartNew(); while([K]::IsWindowVisible($h) -ne $want -and $sw.ElapsedMilliseconds -lt 1500){ Start-Sleep -Milliseconds 5 }; if([K]::IsWindowVisible($h) -eq $want){ $sw.ElapsedMilliseconds }else{ 'FAIL' } }
function Shot($n){ $r=New-Object K+R; [void][K]::GetWindowRect($h,[ref]$r); $b=New-Object Drawing.Bitmap ($r.Rt-$r.L),($r.B-$r.T); $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.L,$r.T,0,0,$b.Size); $b.Save("$Out\home-$n.png"); $g.Dispose(); $b.Dispose() }
function Send($m,$w){ [void][K]::PostMessage($h,$m,[IntPtr]$w,[IntPtr]0); Start-Sleep -Milliseconds 45 }
Press-Home; [void](Wait-Shown $true); Start-Sleep -Milliseconds 300
foreach($c in 'report'.ToCharArray()){ Send 0x102 ([int]$c) }; Start-Sleep -Milliseconds 700; Send 0x100 40; Start-Sleep -Milliseconds 500; Shot 'a'
Send 0x100 93; Start-Sleep -Milliseconds 500; Shot 'b'
Send 0x100 27; Start-Sleep -Milliseconds 600; Shot 'c'
"alive=$(-not $p.HasExited)"; Get-Content "$Out\home-err.txt" -TotalCount 6; if(-not $p.HasExited){ Stop-Process -Id $p.Id }

# Tests the Home key through Windows and the real hook, in a trial instance:
# home.ps1 <exe> <picture folder>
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
Start-Sleep 12
$t=@(); 1..4 | ForEach-Object { Press-Home; $a=Wait-Shown $true; Start-Sleep -Milliseconds 450; Press-Home; $c=Wait-Shown $false; $t+="$a/$c"; Start-Sleep -Milliseconds 450 }
"Home opens/closes (ms): $($t -join '  ')"
Press-Home; [void](Wait-Shown $true); Start-Sleep -Milliseconds 900
# Brightness of the caret column every ~25 ms for 3 s
$r=New-Object K+R; [void][K]::GetWindowRect($h,[ref]$r); $b=New-Object Drawing.Bitmap 1,1; $g=[Drawing.Graphics]::FromImage($b); $v=@(); $sw=[Diagnostics.Stopwatch]::StartNew()
while($sw.ElapsedMilliseconds -lt 3000){ $g.CopyFromScreen($r.L+103,$r.T+60,0,0,$b.Size); $c=$b.GetPixel(0,0); $v+=[int](($c.R+$c.G+$c.B)/3); Start-Sleep -Milliseconds 15 }
"caret samples: $($v -join ' ')"
Shot 1; foreach($c in 'st'.ToCharArray()){ [void][K]::PostMessage($h,0x102,[IntPtr][int]$c,[IntPtr]0) }; Start-Sleep -Milliseconds 1200; Shot 2
$p.Refresh(); "alive=$(-not $p.HasExited) private={0:n1}MB" -f ($p.PrivateMemorySize64/1MB); Get-Content "$Out\home-err.txt" -TotalCount 6; if(-not $p.HasExited){ Stop-Process -Id $p.Id }

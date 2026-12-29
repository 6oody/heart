# Runs the real event loop beside an installed Heart and drives it with
# messages: trial.ps1 <exe> <picture folder> [index folder]
param($Exe,$Out='.',$Index='')
Add-Type -AssemblyName System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices; public class T{
[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(string c,string t);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]public static extern uint GetWindowThreadProcessId(IntPtr h,IntPtr p);
[DllImport("kernel32.dll")]public static extern uint GetCurrentThreadId();
[DllImport("user32.dll")]public static extern bool AttachThreadInput(uint a,uint b,bool on);
[DllImport("user32.dll")]public static extern bool SetKeyboardState(byte[] s);
[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r); public struct R{public int L,T,Rt,B;}
public static void Hold(IntPtr h,int vk,int key){ uint a=GetCurrentThreadId(),b=GetWindowThreadProcessId(h,IntPtr.Zero); AttachThreadInput(a,b,true);
 var s=new byte[256]; s[vk]=0x80; SetKeyboardState(s); PostMessage(h,0x100,(IntPtr)key,IntPtr.Zero); System.Threading.Thread.Sleep(120); SetKeyboardState(new byte[256]); AttachThreadInput(a,b,false);} }'
[void][T]::SetProcessDPIAware()
if($Index){ $env:HEART_TEST_PIPE='1'; $srv=Start-Process $Exe -ArgumentList "index-serve $Index" -PassThru -WindowStyle Hidden }
$p=Start-Process $Exe -ArgumentList '--trial --background' -PassThru -WindowStyle Hidden -RedirectStandardError "$Out\trial-err.txt"
Start-Sleep 3; $h=[T]::FindWindow('HeartTrial','Heart'); if($h -eq [IntPtr]::Zero){ Stop-Process -Id $p.Id; throw 'no trial window' }
function Send($m,$w){ [void][T]::PostMessage($h,$m,[IntPtr]$w,[IntPtr]0); Start-Sleep -Milliseconds 45 }
function Type-Text($t){ foreach($c in $t.ToCharArray()){ Send 0x102 ([int]$c) } }
function Key($k){ Send 0x100 $k; Send 0x101 $k }
function Ctrl($k){ [T]::Hold($h,0x11,$k) }
function Shift($k){ [T]::Hold($h,0x10,$k) }
function Mem($n){ $p.Refresh(); '{0,-26} visible={1,-5} private={2:n1}MB cpu={3:n3}s' -f $n,[T]::IsWindowVisible($h),($p.PrivateMemorySize64/1MB),$p.CPU }
function Shot($n){ if($p.HasExited){ if($Index){ Stop-Process -Id $srv.Id }; throw ("exit $($p.ExitCode) "+"CRASHED before picture $n`n"+((Get-Content "$Out\trial-err.txt" -TotalCount 12) -join "`n")) };  Start-Sleep -Milliseconds 700; $r=New-Object T+R; [void][T]::GetWindowRect($h,[ref]$r); $b=New-Object Drawing.Bitmap ($r.Rt-$r.L),($r.B-$r.T); $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.L,$r.T,0,0,$b.Size); $b.Save("$Out\trial-$n.png"); $g.Dispose(); $b.Dispose() }
Mem 'started hidden'; Start-Sleep 5; Mem 'device dropped'
Send 0x8002 0; Start-Sleep -Milliseconds 400; Key 40; Shot 1; Mem 'app list'
Type-Text 'stem'; Key 37; Key 37; Type-Text 'e'; Key 8; Type-Text 'e'; Shot 2      # "steem": edit inside the word
$keep=$null; $keep=Get-Clipboard -Raw -Format Text -ErrorAction SilentlyContinue
if($keep){ Ctrl 65; Ctrl 88; Type-Text 'x'; Ctrl 86; Ctrl 86; Shot 3; Set-Clipboard -Value $keep } else { 'clipboard holds no text: paste not tried' }
Ctrl 65; Type-Text ([string][char]0x645+[char]0x62D); Key 37; Shot 4
Ctrl 65; Type-Text 'settings'; Start-Sleep -Milliseconds 300; Key 40; Key 40; Key 13; Shot 5; Mem 'settings'
Key 27; Type-Text 'png'; Start-Sleep -Milliseconds 300; Key 40; Shift 32; Start-Sleep -Milliseconds 500; Shot 6
Key 27; Start-Sleep 6; Mem 'idle A'; Start-Sleep 4; Mem 'idle B (cpu must not move)'
if($p.HasExited){'CRASHED'; Get-Content "$Out\trial-err.txt" -TotalCount 12}else{ Stop-Process -Id $p.Id }; if($Index){ Stop-Process -Id $srv.Id }

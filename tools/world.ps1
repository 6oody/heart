# Home in the situations where launchers usually fail. For CI: it presses real
# keys and opens windows in front. world.ps1 <heart.exe> <picture folder>
param($Exe,$Out='.')
if(-not $env:GITHUB_ACTIONS){ throw 'Presses keys and opens windows. Only for CI.' }
$ErrorActionPreference='Stop'; $script:bad=0
. "$PSScriptRoot\away.ps1"
function Check($name,$ok,$saw){ if($ok){ "ok    $name  $saw" }else{ "::error::FAIL $name  $saw"; $script:bad++ } }
Add-Type -AssemblyName System.Drawing,System.Windows.Forms
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices; public class W{
[DllImport("user32.dll")]public static extern bool SetProcessDpiAwarenessContext(IntPtr c);
[DllImport("user32.dll")]public static extern void keybd_event(byte vk,byte scan,uint flags,UIntPtr extra);
[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow(); [DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r); public struct R{public int L,T,Rt,B;}
[DllImport("user32.dll")]public static extern IntPtr WindowFromPoint(P p); public struct P{public int X,Y;}
[DllImport("ntdll.dll")]public static extern int NtSuspendProcess(IntPtr h); [DllImport("ntdll.dll")]public static extern int NtResumeProcess(IntPtr h);
[DllImport("advapi32.dll",SetLastError=true)]static extern bool OpenProcessToken(IntPtr p,uint a,out IntPtr t); [DllImport("kernel32.dll")]static extern IntPtr GetCurrentProcess();
[DllImport("advapi32.dll",SetLastError=true)]static extern bool DuplicateTokenEx(IntPtr t,uint a,IntPtr s,int l,int k,out IntPtr n);
[DllImport("advapi32.dll",SetLastError=true)]static extern bool SetTokenInformation(IntPtr t,int c,ref TML v,int n); struct TML{public IntPtr sid;public uint at;}
[DllImport("advapi32.dll",CharSet=CharSet.Unicode)]static extern bool ConvertStringSidToSid(string s,out IntPtr sid);
[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]struct SI{public int cb;public string r,desk,title;public int x,y,w,h,cx,cy,fill,flags;public short show,cb2;public IntPtr r2,i,o,e;}
[StructLayout(LayoutKind.Sequential)]struct PI{public IntPtr p,t;public int pid,tid;}
[DllImport("advapi32.dll",CharSet=CharSet.Unicode,SetLastError=true)]static extern bool CreateProcessAsUser(IntPtr t,string a,StringBuilder c,IntPtr p,IntPtr th,bool i,uint f,IntPtr e,string d,ref SI s,out PI o);
// Same user, but with the rights of a program not run as administrator.
public static int Medium(string cmd){ IntPtr t,n,sid; if(!OpenProcessToken(GetCurrentProcess(),0xF01FF,out t)||!DuplicateTokenEx(t,0xF01FF,IntPtr.Zero,2,1,out n))throw new Exception("token "+Marshal.GetLastWin32Error());
 ConvertStringSidToSid("S-1-16-8192",out sid); var m=new TML{sid=sid,at=0x20}; if(!SetTokenInformation(n,25,ref m,Marshal.SizeOf(m)+12))throw new Exception("level "+Marshal.GetLastWin32Error());
 var s=new SI();s.cb=Marshal.SizeOf(s); PI o; if(!CreateProcessAsUser(n,null,new StringBuilder(cmd),IntPtr.Zero,IntPtr.Zero,false,0,IntPtr.Zero,null,ref s,out o))throw new Exception("start "+Marshal.GetLastWin32Error()); return o.pid; } }'
[void][W]::SetProcessDpiAwarenessContext([IntPtr]-4)
$log="$(Split-Path $Exe)\heart.log"
function Start-Trial([switch]$Medium){ if($Medium){ $script:p=Get-Process -Id ([W]::Medium("`"$Exe`" --trial --background --hook")) }else{ $script:p=Start-Process $Exe '--trial --background --hook' -PassThru }; Start-Sleep 4; $script:h=[Away]::Trial($p.Id) }
function Press($vk=0x24,$extended=$true){ $f=if($extended){1}else{0}; [W]::keybd_event($vk,0x47,$f,[UIntPtr]::Zero); Start-Sleep -Milliseconds 40; [W]::keybd_event($vk,0x47,($f -bor 2),[UIntPtr]::Zero) }
function Shown($want){ $sw=[Diagnostics.Stopwatch]::StartNew(); while([Away]::IsWindowVisible($h) -ne $want -and $sw.ElapsedMilliseconds -lt 3000){ Start-Sleep -Milliseconds 5; [Windows.Forms.Application]::DoEvents() }; [Away]::IsWindowVisible($h) -eq $want }
function Shot($n){ $s=[Windows.Forms.SystemInformation]::VirtualScreen; $b=New-Object Drawing.Bitmap $s.Width,$s.Height; $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($s.Left,$s.Top,0,0,$b.Size); $b.Save("$Out\world-$n.png"); $g.Dispose(); $b.Dispose() }
function OpenClose($name){ Press; $a=Shown $true; Start-Sleep -Milliseconds 500; $front=[W]::GetForegroundWindow() -eq $h; Shot $name; Press; $b=Shown $false; Start-Sleep -Milliseconds 500; $by=((Get-Content $log | Select-String 'show by=' | Select-Object -Last 1) -replace '.*show by=(.*?) visible.*','$1'); "opened=$a front=$front closed=$b by=$by" }
function Form($text,$full){ $f=New-Object Windows.Forms.Form -Property @{Text=$text;Width=700;Height=400;KeyPreview=$true;StartPosition='CenterScreen'}; if($full){ $f.FormBorderStyle='None'; $f.Bounds=[Windows.Forms.Screen]::PrimaryScreen.Bounds; $f.TopMost=$true; $f.BackColor='DarkGreen' }; $f.Show(); [void][W]::SetForegroundWindow($f.Handle); $f.Activate(); 1..20|%{ [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 20 }; $f }

Start-Trial
$r=OpenClose 'plain'; Check 'Home' ($r -like 'opened=True front=True closed=True*') $r
Press; [void](Shown $true); foreach($c in '10 km in miles'.ToCharArray()){ [void][Away]::PostMessage($h,0x102,[IntPtr][int]$c,[IntPtr]0) }; Start-Sleep 2; Shot 'units'; Press; [void](Shown $false); Start-Sleep -Milliseconds 500
$f=Form 'Full screen, always on top' $true
$r=OpenClose 'fullscreen'; Check 'Home over a full-screen always-on-top program' ($r -like 'opened=True front=True closed=True*') $r; $f.Close()

# Number-pad Home and Ctrl+Home stay with the program in front.
$f=Form 'Editor' $false; $script:got=@(); $f.add_KeyDown({ $script:got+="$($_.KeyData)" })
Press 0x24 $false; Start-Sleep -Milliseconds 400; [Windows.Forms.Application]::DoEvents()
Check 'number-pad Home reaches the program' (($got -contains 'Home') -and -not [Away]::IsWindowVisible($h)) ($got -join ' ')
[W]::keybd_event(0x11,0,0,[UIntPtr]::Zero); Press; [W]::keybd_event(0x11,0,2,[UIntPtr]::Zero); Start-Sleep -Milliseconds 400; [Windows.Forms.Application]::DoEvents()
Check 'Ctrl+Home reaches the program' (($got -match 'Home, Control') -and -not [Away]::IsWindowVisible($h)) ($got -join ' ')
$r=OpenClose 'after-numpad'; Check 'Home still opens Heart afterwards' ($r -like 'opened=True*closed=True*') $r; $f.Close()

# Waking up: Windows tells every window; Heart renews its hook.
[void][Away]::PostMessage($h,0x218,[IntPtr]18,[IntPtr]0); Start-Sleep -Milliseconds 300
$r=OpenClose 'woke'; Check 'Home after waking' ($r -like 'opened=True front=True closed=True*' -and (Get-Content $log -Raw) -match 'woke up') $r

# A hook that answers too late many times is dropped by Windows for good.
[void][W]::NtSuspendProcess($p.Handle); 1..40|%{ [W]::keybd_event(0x87,0,0,[UIntPtr]::Zero); [W]::keybd_event(0x87,0,2,[UIntPtr]::Zero); Start-Sleep -Milliseconds 60 }; Start-Sleep 5; [void][W]::NtResumeProcess($p.Handle); Start-Sleep 1
$r1=OpenClose 'dropped'; $r2=OpenClose 'healed'; Check 'Home after Heart hung long enough to lose its hook' ($r1 -like 'opened=True*closed=True*' -and $r2 -like 'opened=True*closed=True*') "$r1 then $r2"
Stop-Process -Id $p.Id; Start-Sleep 1

# An administrator program in front hides keys from ordinary programs' hooks.
Start-Trial -Medium
# Control: the same Heart with an ordinary program in front.
$np=Get-Process -Id ([W]::Medium("$env:SystemRoot\System32\charmap.exe")); Start-Sleep 3; $np.Refresh(); $nh=$np.MainWindowHandle; [void][W]::SetForegroundWindow($nh); Start-Sleep -Milliseconds 500
$r=OpenClose 'ordinary'; Check 'Home over an ordinary program, both without administrator rights' ($r -like 'opened=True front=True closed=True*') "$r in front before: $($nh -ne 0)"
Stop-Process -Id $np.Id -ErrorAction SilentlyContinue
# Windows keeps the key from Heart here; the service's helper hands it over.
$f=Form 'Administrator program' $false
$r=OpenClose 'admin-alone'; "      without the helper: $r"
$k=Start-Process $Exe '--key --trial' -PassThru -WindowStyle Hidden; Start-Sleep 2
$r=OpenClose 'admin'; Check 'Home over an administrator program' ($r -like 'opened=True front=True closed=True by=hotkey from helper*') $r; $f.Close()
$np=Get-Process -Id ([W]::Medium("$env:SystemRoot\System32\charmap.exe")); Start-Sleep 3; $np.Refresh(); [void][W]::SetForegroundWindow($np.MainWindowHandle); Start-Sleep -Milliseconds 500
$r=OpenClose 'ordinary-again'; Check 'the helper steps aside for ordinary programs' ($r -like 'opened=True front=True closed=True by=hotkey') $r
$k.Refresh(); "      helper private $([math]::Round($k.PrivateMemorySize64/1MB,1)) MB, resident $([math]::Round($k.WorkingSet64/1MB,1)) MB, cpu $($k.CPU) s"
Stop-Process -Id $np.Id,$k.Id,$p.Id -ErrorAction SilentlyContinue
"$script:bad failed"; if($script:bad){ exit 1 }

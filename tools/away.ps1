# Dot-source: Wait-Away <seconds> returns once nobody has used the PC for that
# long and no full-screen program is in front, so tests never interrupt anyone.
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices; public class Away{
[StructLayout(LayoutKind.Sequential)]public struct LI{public uint n,t;} [DllImport("user32.dll")]static extern bool GetLastInputInfo(ref LI i);
[DllImport("shell32.dll")]static extern int SHQueryUserNotificationState(out int s);
public static int Idle(){var i=new LI();i.n=8;GetLastInputInfo(ref i);return (int)((uint)Environment.TickCount-i.t)/1000;}
public static bool Busy(){int s;SHQueryUserNotificationState(out s);return s==2||s==3||s==4;}
delegate bool E(IntPtr h,IntPtr l); [DllImport("user32.dll")]static extern bool EnumWindows(E e,IntPtr l);
[DllImport("user32.dll")]static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetClassName(IntPtr h,StringBuilder b,int n);
public static IntPtr Trial(int pid){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{uint p;GetWindowThreadProcessId(h,out p);if(p==pid){var b=new StringBuilder(64);GetClassName(h,b,64);if(b.ToString()=="HeartTrial")f=h;}return f==IntPtr.Zero;},IntPtr.Zero);return f;}
[DllImport("user32.dll")]public static extern bool PostMessage(IntPtr h,uint m,IntPtr w,IntPtr l);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);}'
function Wait-Away($Seconds=120,$Limit=7200){ if($env:HEART_ASIDE){ return $true }; $sw=[Diagnostics.Stopwatch]::StartNew(); while(([Away]::Idle() -lt $Seconds) -or [Away]::Busy()){ if($sw.Elapsed.TotalSeconds -gt $Limit){ return $false }; Start-Sleep 5 }; $true }

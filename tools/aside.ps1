# Runs a test script on a desktop of its own: windows open and take focus there,
# never in front of whoever is using the PC. aside.ps1 <script.ps1> [arguments]
# Real key presses and screenshots need the real desktop; everything else works.
param($Script,[Parameter(ValueFromRemainingArguments)]$Rest)
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices; public class Aside{
[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]struct SI{public int cb;public string r,desk,title;public int x,y,w,h,cx,cy,fill,flags;public short show,cb2;public IntPtr r2,i,o,e;}
[StructLayout(LayoutKind.Sequential)]struct PI{public IntPtr p,t;public int pid,tid;}
[DllImport("user32.dll",CharSet=CharSet.Unicode,SetLastError=true)]static extern IntPtr CreateDesktop(string n,IntPtr d,IntPtr m,int f,uint a,IntPtr s);
[DllImport("user32.dll")]static extern bool CloseDesktop(IntPtr d);
[DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)]static extern bool CreateProcess(string a,StringBuilder c,IntPtr p,IntPtr t,bool i,uint f,IntPtr e,string d,ref SI s,out PI o);
[DllImport("kernel32.dll")]static extern uint WaitForSingleObject(IntPtr h,uint ms); [DllImport("kernel32.dll")]static extern bool GetExitCodeProcess(IntPtr h,out int c); [DllImport("kernel32.dll")]static extern bool TerminateProcess(IntPtr h,int c);
public static int Run(string cmd,uint ms){ var d=CreateDesktop("HeartTest",IntPtr.Zero,IntPtr.Zero,0,0x10000000,IntPtr.Zero); if(d==IntPtr.Zero)throw new Exception("no desktop "+Marshal.GetLastWin32Error());
 var s=new SI();s.cb=Marshal.SizeOf(s);s.desk="HeartTest"; PI o; if(!CreateProcess(null,new StringBuilder(cmd),IntPtr.Zero,IntPtr.Zero,false,0x08000000,IntPtr.Zero,null,ref s,out o))throw new Exception("start "+Marshal.GetLastWin32Error());
 int c=-1; if(WaitForSingleObject(o.p,ms)!=0)TerminateProcess(o.p,-1); GetExitCodeProcess(o.p,out c); CloseDesktop(d); return c; } }'
$out=[IO.Path]::Combine($(if($env:HEART_OUT){$env:HEART_OUT}else{$env:TEMP}),"aside-$PID.txt"); $env:HEART_ASIDE='1'
$code=[Aside]::Run("powershell.exe -NoProfile -ExecutionPolicy Bypass -Command `"& '$Script' $($Rest|%{"'$_'"}) *> '$out'; exit `$LASTEXITCODE`"",300000)
Get-Content $out; Remove-Item $out; "exit $code"; exit $code

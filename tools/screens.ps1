# Heart on several screens with different scales, for CI: adds virtual displays
# (Virtual Display Driver, MIT), gives each its own scale, and opens Heart on
# every one. screens.ps1 <heart.exe> <picture folder>
param($Exe,$Out='.')
if(-not $env:GITHUB_ACTIONS){ throw 'Installs a display driver. Only for CI.' }
$ErrorActionPreference='Stop'; $script:bad=0; $t=$env:RUNNER_TEMP
. "$PSScriptRoot\away.ps1"
function Check($name,$ok,$saw){ if($ok){ "ok    $name  $saw" }else{ "::error::FAIL $name  $saw"; $script:bad++ } }
function Get-Zip($url,$to){ Invoke-WebRequest $url -OutFile "$to.zip" -UseBasicParsing; Expand-Archive "$to.zip" $to -Force }
Get-Zip 'https://github.com/VirtualDrivers/Virtual-Display-Driver/releases/download/26.12.3/VirtualDisplayDriver-x64.Driver.Only.zip' "$t\vdd"
Get-Zip 'https://github.com/nefarius/nefcon/releases/download/v1.21.1/nefcon_v1.21.1.zip' "$t\nefcon"
$inf=(Get-ChildItem "$t\vdd" -Recurse -Filter *.inf | Select-Object -First 1).FullName; $cat=(Get-ChildItem "$t\vdd" -Recurse -Filter *.cat | Select-Object -First 1).FullName
$cert=(Get-AuthenticodeSignature $cat).SignerCertificate; foreach($s in 'TrustedPublisher','Root'){ $st=New-Object Security.Cryptography.X509Certificates.X509Store $s,'LocalMachine'; $st.Open('ReadWrite'); $st.Add($cert); $st.Close() }
New-Item -ItemType Directory C:\VirtualDisplayDriver -Force | Out-Null
@'
<?xml version='1.0' encoding='utf-8'?>
<vdd_settings><monitors><count>4</count></monitors><gpu><friendlyname>default</friendlyname></gpu><global><g_refresh_rate>60</g_refresh_rate></global>
<resolutions><resolution><width>1920</width><height>1080</height><refresh_rate>60</refresh_rate></resolution><resolution><width>2560</width><height>1440</height><refresh_rate>60</refresh_rate></resolution><resolution><width>3840</width><height>2160</height><refresh_rate>60</refresh_rate></resolution></resolutions>
<logging><SendLogsThroughPipe>false</SendLogsThroughPipe><logging>false</logging><debuglogging>false</debuglogging></logging></vdd_settings>
'@ | Set-Content C:\VirtualDisplayDriver\vdd_settings.xml -Encoding utf8
$nef=(Get-ChildItem "$t\nefcon" -Recurse -Filter nefconc.exe | Where-Object FullName -match 'x64' | Select-Object -First 1).FullName
& $nef install $inf 'Root\MttVDD' | Out-Host; "nefcon exit $LASTEXITCODE"; Start-Sleep 12
Add-Type -AssemblyName System.Drawing
Add-Type 'using System;using System.Collections.Generic;using System.Runtime.InteropServices; public class D{
[DllImport("user32.dll")]public static extern bool SetProcessDpiAwarenessContext(IntPtr c); [DllImport("user32.dll")]public static extern bool SetCursorPos(int x,int y);
[DllImport("user32.dll")]static extern int GetDisplayConfigBufferSizes(uint f,out int p,out int m); [DllImport("user32.dll")]static extern int QueryDisplayConfig(uint f,ref int p,byte[] ps,ref int m,byte[] ms,IntPtr t);
[DllImport("user32.dll")]static extern int DisplayConfigGetDeviceInfo(byte[] r); [DllImport("user32.dll")]static extern int DisplayConfigSetDeviceInfo(byte[] r);
[DllImport("user32.dll")]static extern int SetDisplayConfig(uint p,IntPtr a,uint m,IntPtr b,uint f); public static int Extend(){ return SetDisplayConfig(0,IntPtr.Zero,0,IntPtr.Zero,0x80|4); }
[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r); public struct R{public int L,T,Rt,B;}
[DllImport("user32.dll")]public static extern uint GetDpiForWindow(IntPtr h); [DllImport("shcore.dll")]static extern int GetDpiForMonitor(IntPtr m,int t,out uint x,out uint y);
delegate bool E(IntPtr m,IntPtr d,ref R r,IntPtr l); [DllImport("user32.dll")]static extern bool EnumDisplayMonitors(IntPtr d,IntPtr c,E e,IntPtr l);
public static List<int[]> Screens(){ var o=new List<int[]>(); EnumDisplayMonitors(IntPtr.Zero,IntPtr.Zero,(IntPtr m,IntPtr d,ref R r,IntPtr l)=>{ uint x,y; GetDpiForMonitor(m,0,out x,out y); o.Add(new[]{r.L,r.T,r.Rt,r.B,(int)x}); return true; },IntPtr.Zero); return o; }
static int[] steps={100,125,150,175,200,225,250,300,350,400,450,500};
// Scale of the n-th active path, through the call the Settings app uses.
public static string Scale(int n,int percent){ int p,m; GetDisplayConfigBufferSizes(2,out p,out m); var ps=new byte[72*p]; var ms=new byte[64*m]; int e=QueryDisplayConfig(2,ref p,ps,ref m,ms,IntPtr.Zero); if(e!=0||n>=p)return "paths="+p+" error="+e;
 var g=new byte[32]; BitConverter.GetBytes(-3).CopyTo(g,0); BitConverter.GetBytes(32).CopyTo(g,4); Array.Copy(ps,72*n,g,8,12); e=DisplayConfigGetDeviceInfo(g); if(e!=0)return "get "+e; int min=BitConverter.ToInt32(g,20);
 var s=new byte[24]; BitConverter.GetBytes(-4).CopyTo(s,0); BitConverter.GetBytes(24).CopyTo(s,4); Array.Copy(ps,72*n,s,8,12); BitConverter.GetBytes(Array.IndexOf(steps,percent)+min).CopyTo(s,20); return "set "+DisplayConfigSetDeviceInfo(s); } }'
[void][D]::SetProcessDpiAwarenessContext([IntPtr]-4); "extend: $([D]::Extend())"; Start-Sleep 4
"screens: $(([D]::Screens() | ForEach-Object { $_ -join ',' }) -join ' | ')"
$want=100,125,150,200,100; for($i=0;$i -lt [D]::Screens().Count;$i++){ "scale ${i}: $([D]::Scale($i,$want[$i]))" }; Start-Sleep 4
$all=[D]::Screens(); "screens: $(($all | ForEach-Object { $_ -join ',' }) -join ' | ')"
Check 'more than one screen to test on' ($all.Count -gt 1) "$($all.Count)"
Check 'different scales to test' (@($all | ForEach-Object { $_[4] } | Sort-Object -Unique).Count -gt 1) (($all | ForEach-Object { $_[4] }) -join ' ')
$p=Start-Process $Exe '--trial --background' -PassThru -RedirectStandardError "$Out\screens-err.txt"; Start-Sleep 4; $h=[Away]::Trial($p.Id); $n=0
function Tap{ [void][Away]::PostMessage($h,0x8003,[IntPtr]0,[IntPtr]0) }
foreach($s in $all+@(,$all[0])){ $n++;if($p.HasExited){ Check 'Heart still runs' $false "exit $($p.ExitCode)"; Get-Content "$Out\screens-err.txt" -TotalCount 12; break }; [void][D]::SetCursorPos([int](($s[0]+$s[2])/2),[int]($s[3]-60)); Start-Sleep -Milliseconds 300; Tap; Start-Sleep -Milliseconds 900
  foreach($c in 'no'.ToCharArray()){ [void][Away]::PostMessage($h,0x102,[IntPtr][int]$c,[IntPtr]0) }; Start-Sleep 2
  $r=New-Object D+R; [void][D]::GetWindowRect($h,[ref]$r); $dpi=[D]::GetDpiForWindow($h); $mid=[int](($s[0]+$s[2])/2)
  Check "screen $n, $([int]($s[4]*100/96))%" ([Away]::IsWindowVisible($h) -and $dpi -eq $s[4] -and [math]::Abs(($r.L+$r.Rt)/2-$mid) -le 2 -and ($r.Rt-$r.L) -eq [int][math]::Floor(760*$s[4]/96) -and $r.T -ge $s[1]) "window $($r.L),$($r.T) $($r.Rt-$r.L)x$($r.B-$r.T) dpi $dpi on $($s -join ',')"
  $b=New-Object Drawing.Bitmap ($r.Rt-$r.L),($r.B-$r.T); $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($r.L,$r.T,0,0,$b.Size); $b.Save("$Out\screen-$n-$([int]($s[4]*100/96)).png"); $g.Dispose(); $b.Dispose()
  Tap; Start-Sleep -Milliseconds 700 }
Get-Content "$(Split-Path $Exe)\heart.log" | Select-String 'show by' | Select-Object -Last ($all.Count+1) | ForEach-Object { "      $($_.Line)" }
# A screen that goes away while the panel is open on it.
$last=$all[$all.Count-1]; [void][D]::SetCursorPos([int](($last[0]+$last[2])/2),[int]($last[3]-60)); Tap; Start-Sleep 1
& $nef remove 'Root\MttVDD' | Out-Null; if($LASTEXITCODE){ pnputil /remove-device /deviceid 'Root\MttVDD' | Out-Null }; Start-Sleep 6
$p.Refresh(); if([Away]::IsWindowVisible($h)){ Tap; Start-Sleep 1 }; Tap; Start-Sleep 1; $r=New-Object D+R; [void][D]::GetWindowRect($h,[ref]$r); $left=[D]::Screens()
Check 'opens on a remaining screen after one is unplugged' (-not $p.HasExited -and [Away]::IsWindowVisible($h) -and [bool]($left | Where-Object { $r.L -ge $_[0]-1 -and $r.Rt -le $_[2]+1 })) "screens left $($left.Count), window $($r.L),$($r.T)"
Stop-Process -Id $p.Id -ErrorAction SilentlyContinue
"$script:bad failed"; if($script:bad){ exit 1 }

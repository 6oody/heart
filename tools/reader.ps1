# Reads the live panel as a screen reader does, through Windows' own UI
# Automation and accessibility events: reader.ps1 <exe>
param($Exe)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\away.ps1"
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes,Accessibility
Add-Type -ReferencedAssemblies Accessibility 'using System;using System.Collections.Generic;using System.Runtime.InteropServices;using System.Threading;using Accessibility; public class Ear{
delegate void P(IntPtr k,uint e,IntPtr h,int o,int c,uint t,uint m);
[DllImport("user32.dll")]static extern IntPtr SetWinEventHook(uint a,uint b,IntPtr m,P p,uint pid,uint tid,uint f);
[DllImport("user32.dll")]static extern int GetMessage(out M m,IntPtr h,uint a,uint b); struct M{IntPtr h;uint i;IntPtr w,l;uint t;int x,y;}
[DllImport("oleacc.dll")]static extern int AccessibleObjectFromEvent(IntPtr h,uint o,uint c,out IAccessible a,out object v);
public static List<string> Heard=new List<string>(); static P keep;
public static void Listen(int pid){ var t=new Thread(()=>{ keep=(k,e,h,o,c,tt,m)=>{ if(e!=0x8005&&e!=0x8019)return; IAccessible a;object v; if(AccessibleObjectFromEvent(h,(uint)o,(uint)c,out a,out v)!=0||a==null)return; string n=null; try{n=a.get_accName(v);}catch(Exception x){n="! "+x.Message;} lock(Heard)Heard.Add((e==0x8005?"focus: ":"said: ")+n); };
 SetWinEventHook(0x8005,0x8019,IntPtr.Zero,keep,(uint)pid,0,0); M q; while(GetMessage(out q,IntPtr.Zero,0,0)>0){} }); t.SetApartmentState(ApartmentState.STA); t.IsBackground=true; t.Start(); }
public static string[] Take(){ lock(Heard){ var r=Heard.ToArray(); Heard.Clear(); return r; } } }'
if(-not (Wait-Away 60)){ throw 'PC in use' }
$p=Start-Process $Exe -ArgumentList '--trial --background' -PassThru -WindowStyle Hidden
$bad=0; function Check($what,$ok,$saw){ "{0} {1}: {2}" -f $(if($ok){'ok  '}else{'FAIL'; $script:bad++}),$what,$saw }
try{
  Start-Sleep 3; $h=[Away]::Trial($p.Id); [Ear]::Listen($p.Id); Start-Sleep -Milliseconds 500
  function Send($m,$w){ [void][Away]::PostMessage($h,$m,[IntPtr]$w,[IntPtr]0); Start-Sleep -Milliseconds 60 }
  Send 0x8003 0; Start-Sleep -Milliseconds 900
  $heard=[Ear]::Take(); Check 'opening puts the reader in the field' ($heard -contains 'focus: Search') ($heard -join ' | ')
  foreach($c in 'settin'.ToCharArray()){ Send 0x102 ([int]$c) }; Start-Sleep 2
  $heard=[Ear]::Take(); Check 'the best match is said once typing stops' ([bool]($heard -match '^said: .+, .+\. \d+ results?$')) ($heard -join ' | ')
  Send 0x100 40; Start-Sleep -Milliseconds 400
  $heard=[Ear]::Take(); Check 'Down moves the reader to a result' ([bool]($heard -match '^focus: .+, ')) ($heard -join ' | ')
  $a=[Windows.Automation.AutomationElement]::FromHandle($h); $all=@($a.FindAll('Descendants',[Windows.Automation.Condition]::TrueCondition))
  $field=$all|?{$_.Current.Name -eq 'Search'}|select -First 1; $rows=@($all|?{$_.Current.ControlType.ProgrammaticName -eq 'ControlType.ListItem'})
  $v=$null; if($field -and $field.TryGetCurrentPattern([Windows.Automation.ValuePattern]::Pattern,[ref]$v)){ $v=$v.Current.Value }
  Check 'UI Automation sees the field and its text' ($v -eq 'settin') "$v ($($field.Current.ControlType.ProgrammaticName))"
  Check 'UI Automation sees the results' ($rows.Count -gt 1) "$($rows.Count) rows, first: $($rows[0].Current.Name) at $($rows[0].Current.BoundingRectangle)"
  if(-not $env:HEART_ASIDE){ $on=[Windows.Automation.AutomationElement]::FocusedElement.Current.Name; Check 'Windows agrees where the focus is' ($on -and $on -eq $rows[1].Current.Name) $on }
  Send 0x100 8; Start-Sleep -Milliseconds 300
  $heard=[Ear]::Take(); Check 'Backspace says the letter' ($heard -contains 'said: n') ($heard -join ' | ')
  Send 0x100 37; Start-Sleep -Milliseconds 300
  $heard=[Ear]::Take(); Check 'Left says the letter it passes' ($heard -contains 'said: i') ($heard -join ' | ')
  foreach($c in 'zzqqxx'.ToCharArray()){ Send 0x102 ([int]$c) }; Start-Sleep 2
  $heard=[Ear]::Take(); 'after nonsense: '+($heard -join ' | ')
  $f=$a.FindFirst('Descendants',(New-Object Windows.Automation.PropertyCondition([Windows.Automation.AutomationElement]::NameProperty,'Search'))); $vp=$f.GetCurrentPattern([Windows.Automation.ValuePattern]::Pattern); $vp.SetValue('2+3'); Start-Sleep -Milliseconds 700
  $one=@($a.FindAll('Descendants',[Windows.Automation.Condition]::TrueCondition)|?{$_.Current.ControlType.ProgrammaticName -eq 'ControlType.ListItem'})[0]
  Check 'voice control can write the text' ($vp.Current.Value -eq '2+3' -and $one.Current.Name -like '*5,*') "$($vp.Current.Value) -> $($one.Current.Name)"
  Send 0x100 27; Start-Sleep -Milliseconds 500; $p.Refresh(); Check 'still running' (-not $p.HasExited) "private $([math]::Round($p.PrivateMemorySize64/1MB,1)) MB"
}finally{ if(-not $p.HasExited){ Stop-Process -Id $p.Id } }
"$bad failed"; [Environment]::Exit($bad)

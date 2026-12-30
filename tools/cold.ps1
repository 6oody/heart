# The first open after Windows took a hidden Heart's memory back, several
# rounds, builds in turn: cold.ps1 <rounds> <folder with heart.exe> [<folder> ...]
param([int]$Rounds,[Parameter(ValueFromRemainingArguments)]$Folders)
. "$PSScriptRoot\away.ps1"
Add-Type 'using System;using System.Runtime.InteropServices; public class Trim{ [DllImport("kernel32.dll",EntryPoint="K32EmptyWorkingSet")]public static extern bool Empty(IntPtr h); }'
if(-not (Wait-Away)){ 'PC in use'; exit 1 }
$runs=foreach($f in $Folders){ Remove-Item "$f\heart.log" -ErrorAction SilentlyContinue; [pscustomobject]@{F=$f;P=(Start-Process "$f\heart.exe" -ArgumentList '--trial --background' -PassThru -WindowStyle Hidden)} }
Start-Sleep 12
foreach($i in 1..$Rounds){ foreach($r in $runs){ $r.P.Refresh(); [void][Trim]::Empty($r.P.Handle); Start-Sleep 1; $r.P.Refresh(); $ws=$r.P.WorkingSet64/1MB; $priv=$r.P.PrivateMemorySize64/1MB; $h=[Away]::Trial($r.P.Id)
  [void][Away]::PostMessage($h,0x8003,[IntPtr]0,[IntPtr]0); Start-Sleep -Milliseconds 2500; $r.P.Refresh(); $open=$r.P.PrivateMemorySize64/1MB; [void][Away]::PostMessage($h,0x8003,[IntPtr]0,[IntPtr]0); Start-Sleep 7
  $l=(Get-Content "$($r.F)\heart.log" | Select-String 'show by')[-1].Line; '{0,-6} resident before={1,5:n1}MB private hidden={2,5:n1} open={3,5:n1}  {4}' -f (Split-Path $r.F -Leaf),$ws,$priv,$open,($l -replace '.*size=\S+ ','') } }
$runs|%{ Stop-Process -Id $_.P.Id }

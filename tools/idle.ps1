# How long the first open takes after a real break, for one or more builds side
# by side: idle.ps1 <minutes> <folder with heart.exe> [<folder> ...]
# Each is left alone for that long, then opened and closed twice.
param([int]$Minutes,[Parameter(ValueFromRemainingArguments)]$Folders)
. "$PSScriptRoot\away.ps1"
$runs=foreach($f in $Folders){ Remove-Item "$f\heart.log" -ErrorAction SilentlyContinue; [pscustomobject]@{F=$f;P=(Start-Process "$f\heart.exe" -ArgumentList '--trial --background' -PassThru -WindowStyle Hidden)} }
function Mem($n){ foreach($r in $runs){ $r.P.Refresh(); '{0,-14} {1,-22} private={2:n1}MB resident={3:n1}MB cpu={4:n2}s' -f $n,(Split-Path $r.F -Leaf),($r.P.PrivateMemorySize64/1MB),($r.P.WorkingSet64/1MB),$r.P.CPU } }
function Tap($r){ $h=[Away]::Trial($r.P.Id); [void][Away]::PostMessage($h,0x8003,[IntPtr]0,[IntPtr]0) }
Start-Sleep 20; Mem 'after start'
Start-Sleep ($Minutes*60); Mem 'after the break'
if(-not (Wait-Away)){ 'PC in use: not opened'; $runs|%{ Stop-Process -Id $_.P.Id }; exit 1 }
foreach($r in $runs){ foreach($i in 1,2){ Tap $r; Start-Sleep -Milliseconds 2600; Tap $r; Start-Sleep -Milliseconds 900 } }
Mem 'after opening'
foreach($r in $runs){ "-- $(Split-Path $r.F -Leaf)"; Get-Content "$($r.F)\heart.log" | Select-String 'show by' ; Stop-Process -Id $r.P.Id }

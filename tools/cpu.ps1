# Processor time and memory of an open panel, builds in turn:
# cpu.ps1 <folder with heart.exe> [<folder> ...]
. "$PSScriptRoot\away.ps1"
if(-not (Wait-Away)){ 'PC in use'; exit 1 }
foreach($f in $args){ $p=Start-Process "$f\heart.exe" -ArgumentList '--trial --background' -PassThru -WindowStyle Hidden; Start-Sleep 8; $h=[Away]::Trial($p.Id); $n=Split-Path $f -Leaf
  function Cpu($s){ $p.Refresh(); $a=$p.TotalProcessorTime.TotalMilliseconds; Start-Sleep $s; $p.Refresh(); ($p.TotalProcessorTime.TotalMilliseconds-$a)/($s*10) }
  function Send($m,$w){ [void][Away]::PostMessage($h,$m,[IntPtr]$w,[IntPtr]0) }
  $hidden=Cpu 5; Send 0x8003 0; Start-Sleep 2; $bar=Cpu 8; Send 0x102 ([int][char]'e'); Start-Sleep 6; $list=Cpu 8
  $p.Refresh(); $a=$p.TotalProcessorTime.TotalMilliseconds; 1..40|%{ Send 0x100 40; Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 400; $p.Refresh(); $move=($p.TotalProcessorTime.TotalMilliseconds-$a)/24
  '{0,-6} % of one core: hidden={1:n2} bar open={2:n2} list open={3:n2} holding Down={4:n1}   private={5:n1}MB' -f $n,$hidden,$bar,$list,$move,($p.PrivateMemorySize64/1MB); Stop-Process -Id $p.Id }

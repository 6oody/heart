# Builds index files from dumps and measures the server: index-bench.ps1 <exe> <folder> [-Import]
param($Exe,$Folder,[switch]$Import)
if($Import){ foreach($l in 'H','C'){ $sw=[Diagnostics.Stopwatch]::StartNew(); $p=Start-Process $Exe -ArgumentList "index-import $Folder\$l.dump $Folder\$l.idx $l" -PassThru -WindowStyle Hidden; $h=$p.Handle; $m=0
  while(-not $p.HasExited){ $p.Refresh(); try{$m=[Math]::Max($m,$p.PrivateMemorySize64)}catch{}; Start-Sleep -Milliseconds 40 }
  '{0}: exit={1} {2:n1}s peak private={3:n0}MB file={4:n0}MB' -f $l,$p.ExitCode,$sw.Elapsed.TotalSeconds,($m/1MB),((Get-Item "$Folder\$l.idx").Length/1MB) } }
$s=Start-Process $Exe -ArgumentList "index-serve $Folder" -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 1500
function Mem($n){ $s.Refresh(); $c=(Get-Counter "\Process($($s.ProcessName)*)\Working Set - Private" -ErrorAction SilentlyContinue).CounterSamples; '{0,-22} private={1:n1}MB working set={2:n1}MB' -f $n,($s.PrivateMemorySize64/1MB),($s.WorkingSet64/1MB) }
Mem 'loaded'
$env:HEART_TEST_PIPE='1'; $o=[IO.Path]::GetTempFileName()
$c=Start-Process $Exe -ArgumentList 'pipe-bench' -PassThru -WindowStyle Hidden -RedirectStandardOutput $o; [void]$c.WaitForExit(40000); Get-Content $o -Encoding UTF8; Remove-Item $o
Mem 'after searches'; Start-Sleep 24; Mem 'idle 24 s'
if($s.HasExited){"SERVER EXITED $($s.ExitCode)"}else{Stop-Process -Id $s.Id}

# Samples a Heart run: measure.ps1 <exe> <mode>
param($Exe,$Mode='mem-test')
$out=[IO.Path]::GetTempFileName()
$p=Start-Process $Exe -ArgumentList $Mode -PassThru -WindowStyle Hidden -RedirectStandardOutput $out
$sw=[Diagnostics.Stopwatch]::StartNew(); $last=0
while(-not $p.HasExited -and $sw.Elapsed.TotalSeconds -lt 50){
  Start-Sleep -Milliseconds 100; $l=@(Get-Content $out)
  if($l.Count -gt $last){ Start-Sleep -Milliseconds 1000; $p.Refresh(); '{0,-62} private={1:n1}MB ws={2:n1}MB' -f $l[-1],($p.PrivateMemorySize64/1MB),($p.WorkingSet64/1MB); $last=$l.Count }
}
if(-not $p.HasExited){$p.Kill()}; "exit=$($p.ExitCode)"; Remove-Item $out

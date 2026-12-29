# Runs `heart.exe try <query>` and saves a picture of the panel at each open.
param($Exe,$Query='chr',$Out='.',$Index='')
if($Index){ $env:HEART_TEST_PIPE='1'; $srv=Start-Process $Exe -ArgumentList "index-serve $Index" -PassThru -WindowStyle Hidden; Start-Sleep -Milliseconds 1200 }
Add-Type -AssemblyName System.Drawing
Add-Type 'using System.Runtime.InteropServices; public class D{[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[void][D]::SetProcessDPIAware()
$o=[IO.Path]::GetTempFileName()
$p=Start-Process $Exe -ArgumentList "try `"$Query`"" -PassThru -WindowStyle Hidden -RedirectStandardOutput $o
$sw=[Diagnostics.Stopwatch]::StartNew(); $n=0
while(-not $p.HasExited -and $sw.Elapsed.TotalSeconds -lt 40){ Start-Sleep -Milliseconds 80; $l=@(Get-Content $o)
  if($l.Count -gt $n){ $n=$l.Count; if($l[-1] -eq 'idle'){ Start-Sleep -Milliseconds 700; $p.Refresh(); 'hidden+idle private={0:n1}MB' -f ($p.PrivateMemorySize64/1MB); continue }
    Start-Sleep -Milliseconds 250; $r=($l[-1] -replace '.*rect=','').Split(',')
    $b=New-Object Drawing.Bitmap ([int]$r[2]),([int]$r[3]); $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen([int]$r[0],[int]$r[1],0,0,$b.Size); $b.Save("$Out\try-$n.png"); $g.Dispose(); $b.Dispose(); $l[-1] } }
if(-not $p.HasExited){$p.Kill();'TIMEOUT'}; $p.WaitForExit(); Remove-Item $o -ErrorAction SilentlyContinue
if($Index){ Stop-Process -Id $srv.Id -ErrorAction SilentlyContinue }

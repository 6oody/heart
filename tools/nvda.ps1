# Heart with a real screen reader: installs nothing, runs a portable NVDA with
# its silent voice and checks what it would have said. CI only.
param($Exe,$Out='.')
if(-not $env:GITHUB_ACTIONS){ throw 'Starts a screen reader. Only for CI.' }
$ErrorActionPreference='Stop'; $script:bad=0
. "$PSScriptRoot\away.ps1"
$v='2025.3.2'; $setup="$env:RUNNER_TEMP\nvda.exe"; Invoke-WebRequest "https://github.com/nvaccess/nvda/releases/download/release-$v/nvda_$v.exe" -OutFile $setup -UseBasicParsing
if((Get-AuthenticodeSignature $setup).Status -ne 'Valid'){ throw 'NVDA download is not signed' }
$dir="$env:RUNNER_TEMP\nvda"; $log="$env:RUNNER_TEMP\nvda.log"
$i=Start-Process $setup "--create-portable-silent --portable-path=`"$dir`" --minimal" -PassThru; [void]$i.WaitForExit(180000)
New-Item -ItemType Directory "$dir\userConfig" -Force | Out-Null
"schemaVersion = 13`n[general]`n`tshowWelcomeDialogAtStartup = False`n[update]`n`tautoCheck = False`n`taskedAllowUsageStats = True`n[speech]`n`tsynth = silence" | Set-Content "$dir\userConfig\nvda.ini" -Encoding ascii
$n=Start-Process "$dir\nvda.exe" "--minimal --log-level=12 --log-file=`"$log`"" -PassThru; Start-Sleep 20
Add-Type 'using System;using System.Runtime.InteropServices; public class K2{ [DllImport("user32.dll")]public static extern void keybd_event(byte vk,byte scan,uint flags,UIntPtr extra); public static void Tap(byte vk,uint f){ keybd_event(vk,0,f,UIntPtr.Zero); System.Threading.Thread.Sleep(40); keybd_event(vk,0,f|2,UIntPtr.Zero); System.Threading.Thread.Sleep(120);} }'
$p=Start-Process $Exe '--trial --background --hook' -PassThru; Start-Sleep 4
function Said{ $t=Get-Content $log -Raw -Encoding UTF8; $new=$t.Substring($script:at); $script:at=$t.Length; ([regex]::Matches($new,"Speaking \[(.*?)\]\r?\n") | ForEach-Object { $_.Groups[1].Value }) -join ' / ' }
function Check($name,$ok,$saw){ if($ok){ "ok    ${name}: $saw" }else{ "::error::FAIL ${name}: $saw"; $script:bad++ } }
$at=(Get-Content $log -Raw -Encoding UTF8).Length
[K2]::Tap(0x24,1); Start-Sleep 2; $s=Said; Check 'opening' ($s -match 'Search') $s
foreach($c in 'PAINT'.ToCharArray()){ [K2]::Tap([byte]$c,0) }; Start-Sleep 3; $s=Said; Check 'best match' ($s -match '\d+ results?') $s
[K2]::Tap(0x28,1); Start-Sleep 2; $s=Said; Check 'next result' ($s.Length -gt 3) $s
[K2]::Tap(0x08,0); Start-Sleep 1; $s=Said; Check 'Backspace' ($s -match "'t'|'T'|\bt\b") $s
[K2]::Tap(0x24,1); Start-Sleep 1; Check 'Heart still runs' (-not $p.HasExited) ''
Stop-Process -Id $p.Id -ErrorAction SilentlyContinue; Stop-Process -Id $n.Id -Force -ErrorAction SilentlyContinue; Get-Process nvda* -ErrorAction SilentlyContinue | Stop-Process -Force
Select-String -Path $log -Pattern 'ERROR|heart' | Select-Object -First 15 | ForEach-Object { "nvda: $($_.Line)" }
"$script:bad failed"; if($script:bad){ exit 1 }

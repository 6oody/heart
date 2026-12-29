# Blood compiler, Clang and the Windows SDK for later steps of a GitHub job.
$ErrorActionPreference='Stop'
$zip="$env:RUNNER_TEMP\blood.zip"; Invoke-WebRequest $env:BLOOD_URL -OutFile $zip
if((Get-FileHash $zip).Hash -ne $env:BLOOD_SHA256){ throw 'The Blood compiler download does not match its checksum' }
Expand-Archive $zip "$env:RUNNER_TEMP\blood"; $blood=(Get-ChildItem "$env:RUNNER_TEMP\blood" -Recurse -Filter blood.exe | Select-Object -First 1).FullName
$vs=& "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && set" | ForEach-Object { if($_ -match '^(INCLUDE|LIB|LIBPATH)=(.*)$'){ "$($matches[1])=$($matches[2])" >> $env:GITHUB_ENV } }
"BLOOD=$blood" >> $env:GITHUB_ENV; "BLOOD_CC=$env:ProgramFiles\LLVM\bin\clang.exe" >> $env:GITHUB_ENV; "BLOOD_CPU=generic" >> $env:GITHUB_ENV; "BLOOD_DAEMON=0" >> $env:GITHUB_ENV
"$env:ProgramFiles\LLVM\bin" >> $env:GITHUB_PATH
& $blood -V; & "$env:ProgramFiles\LLVM\bin\clang.exe" --version | Select-Object -First 1

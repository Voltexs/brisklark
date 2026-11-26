# Builds target\installer\Brisklark-Setup.exe with IExpress, which ships with Windows.
$root = Split-Path $PSScriptRoot
# cargo reports progress on stderr, so 'Stop' is set only after it.
# From the repo root, so .cargo\config.toml (static C runtime) applies.
Push-Location $root
cmd /c "cargo +stable-x86_64-pc-windows-msvc build --release 2>&1"
Pop-Location
if ($LASTEXITCODE) { exit $LASTEXITCODE }
$ErrorActionPreference = 'Stop'
$out = "$root\target\installer"
$stage = "$out\stage"
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item -Force "$root\target\release\brisklark.exe", "$PSScriptRoot\install.ps1", "$PSScriptRoot\uninstall.ps1" $stage
@"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=1
HideExtractAnimation=1
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=%InstallPrompt%
DisplayLicense=%DisplayLicense%
FinishMessage=%FinishMessage%
TargetName=%TargetName%
FriendlyName=%FriendlyName%
AppLaunched=%AppLaunched%
PostInstallCmd=<None>
AdminQuietInstCmd=%AdminQuietInstCmd%
UserQuietInstCmd=%UserQuietInstCmd%
SourceFiles=SourceFiles
[Strings]
InstallPrompt=Install Brisklark?
DisplayLicense=
FinishMessage=Brisklark is installed. A shortcut is on your desktop.
TargetName=$out\Brisklark-Setup.exe
FriendlyName=Brisklark Setup
AppLaunched=powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File install.ps1
AdminQuietInstCmd=powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File install.ps1
UserQuietInstCmd=powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File install.ps1
FILE0="brisklark.exe"
FILE1="install.ps1"
FILE2="uninstall.ps1"
[SourceFiles]
SourceFiles0=$stage\
[SourceFiles0]
%FILE0%=
%FILE1%=
%FILE2%=
"@ | Set-Content -Encoding ASCII "$out\setup.sed"
iexpress.exe /N /Q "$out\setup.sed" | Out-Null
# iexpress returns before it finishes writing.
while (Get-Process iexpress -ErrorAction SilentlyContinue) { Start-Sleep -Milliseconds 300 }
# "Setup" in the name makes Windows ask for admin; this is a per-user install, so it must run as the user.
$mt = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\mt.exe" | Sort-Object FullName | Select-Object -Last 1
& $mt.FullName -nologo -manifest "$PSScriptRoot\asinvoker.manifest" "-outputresource:$out\Brisklark-Setup.exe;#1"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
Get-Item "$out\Brisklark-Setup.exe"

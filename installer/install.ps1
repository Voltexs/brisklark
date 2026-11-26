# Installs Brisklark for the current user: no admin needed.
$ErrorActionPreference = 'Stop'
$app = Join-Path $env:LOCALAPPDATA 'BrisklarkSoftware\Brisklark-Browser\Application'
$exe = Join-Path $app 'brisklark.exe'

# A running copy holds the exe open.
Get-Process brisklark -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe } | Stop-Process -Force
Start-Sleep -Milliseconds 500
New-Item -ItemType Directory -Force $app | Out-Null
Copy-Item -Force (Join-Path $PSScriptRoot 'brisklark.exe') $exe
Copy-Item -Force (Join-Path $PSScriptRoot 'uninstall.ps1') $app

$sh = New-Object -ComObject WScript.Shell
$lnk = $sh.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Brisklark.lnk'))
$lnk.TargetPath = $exe; $lnk.WorkingDirectory = $app; $lnk.IconLocation = "$exe,0"; $lnk.Save()

# Listed as a browser, so it can be picked in Settings > Default apps.
$base = 'HKCU:\Software\Clients\StartMenuInternet\Brisklark'
$cls = 'HKCU:\Software\Classes\BrisklarkURL'
foreach ($k in "$base\Capabilities\URLAssociations", "$base\Capabilities\FileAssociations", "$base\DefaultIcon", "$base\shell\open\command", "$cls\DefaultIcon", "$cls\shell\open\command", 'HKCU:\Software\RegisteredApplications') { New-Item -Force $k | Out-Null }
Set-ItemProperty $base '(default)' 'Brisklark'
Set-ItemProperty "$base\DefaultIcon" '(default)' "$exe,0"
Set-ItemProperty "$base\shell\open\command" '(default)' "`"$exe`""
Set-ItemProperty "$base\Capabilities" 'ApplicationName' 'Brisklark'
Set-ItemProperty "$base\Capabilities" 'ApplicationDescription' 'Brisklark web browser'
Set-ItemProperty "$base\Capabilities" 'ApplicationIcon' "$exe,0"
foreach ($p in 'http', 'https') { Set-ItemProperty "$base\Capabilities\URLAssociations" $p 'BrisklarkURL' }
foreach ($e in '.htm', '.html') { Set-ItemProperty "$base\Capabilities\FileAssociations" $e 'BrisklarkURL' }
Set-ItemProperty $cls '(default)' 'Brisklark Document'
Set-ItemProperty $cls 'URL Protocol' ''
Set-ItemProperty "$cls\DefaultIcon" '(default)' "$exe,0"
Set-ItemProperty "$cls\shell\open\command" '(default)' "`"$exe`" `"%1`""
Set-ItemProperty 'HKCU:\Software\RegisteredApplications' 'Brisklark' 'Software\Clients\StartMenuInternet\Brisklark\Capabilities'

# Settings > Apps lists it with an Uninstall button.
$un = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Brisklark'
New-Item -Force $un | Out-Null
Set-ItemProperty $un 'DisplayName' 'Brisklark'
Set-ItemProperty $un 'Publisher' 'BrisklarkSoftware'
Set-ItemProperty $un 'DisplayIcon' "$exe,0"
Set-ItemProperty $un 'InstallLocation' $app
Set-ItemProperty $un 'UninstallString' "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$app\uninstall.ps1`""
Set-ItemProperty $un 'NoModify' 1 -Type DWord
Set-ItemProperty $un 'NoRepair' 1 -Type DWord

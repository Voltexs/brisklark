# Removes the program, shortcut and registration. Leaves %LOCALAPPDATA%\Brisklark (bookmarks, history, logins) alone.
$app = Join-Path $env:LOCALAPPDATA 'BrisklarkSoftware\Brisklark-Browser\Application'
Get-Process brisklark -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq (Join-Path $app 'brisklark.exe') } | Stop-Process -Force
Start-Sleep -Milliseconds 500
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Brisklark.lnk')
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue 'HKCU:\Software\Clients\StartMenuInternet\Brisklark', 'HKCU:\Software\Classes\BrisklarkURL', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Brisklark'
Remove-ItemProperty -ErrorAction SilentlyContinue 'HKCU:\Software\RegisteredApplications' 'Brisklark'
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $app
$vendor = Split-Path (Split-Path $app)
if (-not (Get-ChildItem -Recurse $vendor -ErrorAction SilentlyContinue)) { Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $vendor }

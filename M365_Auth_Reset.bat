@echo off
::   $file:M365_Auth_Reset.bat created 2026-12-17 11:30 AM Mitteleuropäische Zeit
::   $Id:Code_B
::
::   Don Matteo <think@unblog.ch> Dez 17, 2026.
::   Copyright(c) 2010-2026 A-Enterprise GmbH.
::
::   Released under the GNU General Public License WITHOUT ANY WARRANTY.
::   See LICENSE.TXT for details.
::
::   vim: expandtab sw=4 ts=4 sts=4:

title Microsoft 365 Authentication & Token Cache Reset (Error 2605)

:: M365_Auth_Reset.bat - Reset Microsoft 365 WAM Token Cache & Office Identities
:: 1. Check for Administrator privileges (required for PendingFileRenameOperations)
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo =====================================================================
    echo ERROR: Please right-click this script and select "Run as administrator"!
    echo (Required to schedule the boot-time folder rename in HKLM)
    echo =====================================================================
    pause
    exit /b 1
)

echo =====================================================================
echo Resetting Microsoft 365 Token Cache (WAM) and Office Identities
echo =====================================================================
echo.

echo [1/5] Terminating running Office and authentication processes...
taskkill /F /IM winword.exe /T >nul 2>&1
taskkill /F /IM excel.exe /T >nul 2>&1
taskkill /F /IM powerpnt.exe /T >nul 2>&1
taskkill /F /IM outlook.exe /T >nul 2>&1
taskkill /F /IM ms-teams.exe /T >nul 2>&1
taskkill /F /IM teams.exe /T >nul 2>&1
taskkill /F /IM onedrive.exe /T >nul 2>&1
taskkill /F /IM Microsoft.AAD.BrokerPlugin.exe /T >nul 2>&1
timeout /t 2 /nobreak >nul

echo [2/5] Cleaning Office identities in the Registry...
reg delete "HKCU\Software\Microsoft\Office\16.0\Common\Identity\Identities" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Office\16.0\Common\Identity" /va /f >nul 2>&1

echo [3/5] Deleting local Office caches (OneAuth & IdentityCache)...
if exist "%localappdata%\Microsoft\OneAuth" (
    rmdir /s /q "%localappdata%\Microsoft\OneAuth" >nul 2>&1
)
if exist "%localappdata%\Microsoft\IdentityCache" (
    rmdir /s /q "%localappdata%\Microsoft\IdentityCache" >nul 2>&1
)

echo [4/5] Removing old .old backup folders of BrokerPlugin...
for /d %%D in ("%localappdata%\Packages\Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy.old*") do (
    echo       -> Deleting: %%~nxD
    rmdir /s /q "%%D" >nul 2>&1
)

echo [5/5] Scheduling rename of Microsoft.AAD.BrokerPlugin on next reboot...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$src = '\??\' + $env:LOCALAPPDATA + '\Packages\Microsoft.AAD.BrokerPlugin_cw5n1h2txyewy';" ^
    "$dst = $src + '.old_' + (Get-Random);" ^
    "$key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager';" ^
    "$val = (Get-ItemProperty -Path $key -Name PendingFileRenameOperations -ErrorAction SilentlyContinue).PendingFileRenameOperations;" ^
    "if ($null -eq $val) { $val = @() };" ^
    "Set-ItemProperty -Path $key -Name PendingFileRenameOperations -Value ($val + @($src, $dst))"

if %errorlevel% equ 0 (
    echo       -> Rename successfully scheduled for the next boot!
) else (
    echo       -> WARNING: Could not set Registry entry.
)

echo.
echo =====================================================================
echo Process completed!
echo The WAM folder will be renamed automatically on the next normal reboot.
echo Afterwards, you can sign back into Word or Outlook.
echo =====================================================================
echo.
set /p RESTART="Do you want to restart your PC now? (Y/N): "
if /i "%RESTART%"=="Y" (
    shutdown /r /t 5 /c "Restarting to complete Microsoft 365 token cache reset..."
)

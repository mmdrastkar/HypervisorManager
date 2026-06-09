@echo off
:: ============================================================
::  HypervisorManager (HVM) v2.0
::  https://github.com/mmdrastkar/HypervisorManager
::
::  Toggle the Windows Hypervisor Platform between:
::   [auto]  AI Mode   - WSL2 / Docker / Ollama / LM Studio
::   [off]   Lab Mode  - PNETLab / VMware Workstation / GNS3
::
::  License: MIT
:: ============================================================
title HypervisorManager [HVM] v2.0
setlocal EnableDelayedExpansion
chcp 65001 >nul 2>&1

set "VER=2.0"
set "LOGFILE=%~dp0HVM_changelog.log"

:: ---- Auto-elevate to Administrator -------------------------
net session >nul 2>&1
if %errorLevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs" 2>nul
    exit /b
)

:: ============================================================
:MENU
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   HypervisorManager  ^|  HVM v%VER%
echo   VT-x Toggle  -  Local AI  ^&  VMware Workstation
echo  ============================================================
echo.
call :STATUS_LINE
echo.
echo  ============================================================
echo.
echo   [1]  AI Mode     -  Enable  Hypervisor  (WSL2 / Docker / Ollama)
echo   [2]  Lab Mode    -  Disable Hypervisor  (PNETLab / VMware)
echo   [3]  Status      -  View Full System Info
echo   [4]  Log         -  View Change History
echo   [5]  About
echo   [0]  Exit
echo.
echo  ============================================================
echo.
set "CH="
set /p "CH=   Option: "

if "!CH!"=="1" goto ENABLE
if "!CH!"=="2" goto DISABLE
if "!CH!"=="3" goto STATUS
if "!CH!"=="4" goto LOG_VIEW
if "!CH!"=="5" goto ABOUT
if "!CH!"=="0" goto EXIT
goto MENU


:: ============================================================
:ENABLE
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   Switch to AI Mode  -  Enable Hypervisor
echo  ============================================================
echo.
echo   Command to execute:
echo     bcdedit /set hypervisorlaunchtype auto
echo.
echo   After restart, these will work normally:
echo    [+]  WSL2  (Windows Subsystem for Linux)
echo    [+]  Docker Desktop
echo    [+]  Ollama / LM Studio / Jan / Open WebUI
echo    [+]  Hyper-V virtual machines
echo.
echo   Trade-off:
echo    [-]  VMware Workstation loses hardware VT-x
echo    [-]  Nested virtualization inside VMware is disabled
echo.
echo  ------------------------------------------------------------
set "C="
set /p "C=   Apply AI Mode? [Y/N]: "
if /i "!C!" neq "Y" goto MENU

echo.
bcdedit /set hypervisorlaunchtype auto >nul 2>&1
if !errorlevel!==0 (
    color 0a
    call :LOG_WRITE "AI Mode ENABLED -- hypervisorlaunchtype = auto"
    echo   [OK]  hypervisorlaunchtype set to: auto
    echo.
    echo  ============================================================
    echo   Restart required to apply changes.
    echo  ============================================================
    echo.
    set "R="
    set /p "R=   Restart now? [Y/N]: "
    if /i "!R!"=="Y" (
        shutdown /r /t 5 /c "HVM: Switching to AI Mode"
        exit /b 0
    )
) else (
    color 0c
    echo   [ERROR]  bcdedit failed. Ensure the script runs as Administrator.
)
echo.
pause
color 07
goto MENU


:: ============================================================
:DISABLE
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   Switch to Lab Mode  -  Disable Hypervisor
echo  ============================================================
echo.
echo   Command to execute:
echo     bcdedit /set hypervisorlaunchtype off
echo.
echo   After restart, these will work with full hardware VT-x:
echo    [+]  VMware Workstation (full CPU virtualization)
echo    [+]  PNETLab
echo    [+]  GNS3 with VMware backend
echo    [+]  Any tool requiring bare-metal VT-x access
echo.
echo   Trade-off:
echo    [-]  WSL2 will not start
echo    [-]  Docker Desktop will not start
echo    [-]  Switch back to AI Mode to restore these
echo.
echo  ------------------------------------------------------------
set "C="
set /p "C=   Apply Lab Mode? [Y/N]: "
if /i "!C!" neq "Y" goto MENU

echo.
bcdedit /set hypervisorlaunchtype off >nul 2>&1
if !errorlevel!==0 (
    color 0a
    call :LOG_WRITE "Lab Mode ENABLED -- hypervisorlaunchtype = off"
    echo   [OK]  hypervisorlaunchtype set to: off
    echo.
    echo  ============================================================
    echo   Restart required to apply changes.
    echo  ============================================================
    echo.
    set "R="
    set /p "R=   Restart now? [Y/N]: "
    if /i "!R!"=="Y" (
        shutdown /r /t 5 /c "HVM: Switching to Lab Mode"
        exit /b 0
    )
) else (
    color 0c
    echo   [ERROR]  bcdedit failed. Ensure the script runs as Administrator.
)
echo.
pause
color 07
goto MENU


:: ============================================================
:STATUS
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   Full Hypervisor Status
echo  ============================================================
echo.
echo   [Boot Configuration Data - Current Entry]
echo.
bcdedit /enum {current} | findstr /i "hypervisor"
echo.
echo  ------------------------------------------------------------
echo.
echo   [Windows Optional Features]
echo.
powershell -NoLogo -NonInteractive -Command "Get-WindowsOptionalFeature -Online | Where-Object { $_.FeatureName -match 'Hyper|VirtualMachine|Containers|WSL' } | Sort-Object FeatureName | Format-Table FeatureName, State -AutoSize" 2>nul
if errorlevel 1 echo   (PowerShell feature query unavailable)
echo.
echo  ------------------------------------------------------------
echo.
echo   Value Reference:
echo     auto  =  Hypervisor ENABLED   (AI Mode)
echo     off   =  Hypervisor DISABLED  (Lab Mode)
echo.
echo  ============================================================
echo.
pause
goto MENU


:: ============================================================
:LOG_VIEW
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   Change Log
echo  ------------------------------------------------------------
echo   File: %LOGFILE%
echo  ============================================================
echo.
if exist "%LOGFILE%" (
    type "%LOGFILE%"
) else (
    echo   No changes have been recorded yet.
    echo   A log entry is saved each time you switch modes.
)
echo.
echo  ============================================================
echo.
pause
goto MENU


:: ============================================================
:ABOUT
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   About  -  HypervisorManager (HVM) v%VER%
echo  ============================================================
echo.
echo   The Problem:
echo.
echo   Windows Hypervisor Platform (Hyper-V) and VMware Workstation
echo   both require exclusive access to Intel VT-x / AMD-V.
echo.
echo   When Hyper-V occupies ring -1, VMware is forced into software
echo   emulation. This breaks PNETLab, disables nested VT-x, and
echo   degrades all virtualization performance inside VMware.
echo.
echo   The Solution:
echo.
echo    AI Mode   [auto] : WSL2, Docker, Ollama, LM Studio
echo    Lab Mode  [off]  : PNETLab, VMware full VT-x, GNS3
echo.
echo   Command Reference:
echo.
echo     bcdedit /set hypervisorlaunchtype auto   (AI Mode)
echo     bcdedit /set hypervisorlaunchtype off    (Lab Mode)
echo.
echo   A restart is required after each switch.
echo.
echo  ------------------------------------------------------------
echo   License   :  MIT
echo   Platform  :  Windows 10 / 11  (64-bit)
echo   GitHub    :  https://github.com/mmdrastkar/HypervisorManager
echo  ============================================================
echo.
pause
goto MENU


:: ============================================================
:EXIT
:: ============================================================
cls
color 07
echo.
echo  ============================================================
echo   HypervisorManager v%VER%  -  Goodbye
echo  ============================================================
echo.
echo   Reminder: Changes take effect only after a full restart.
echo.
timeout /t 2 /nobreak >nul
endlocal
exit /b 0


:: ============================================================
:: Subroutines  (called via CALL :label, return via EXIT /B)
:: ============================================================

:STATUS_LINE
:: Reads current hypervisorlaunchtype from BCD and prints one line
set "HV=unknown"
for /f "tokens=2" %%A in ('bcdedit /enum {current} 2^>nul ^| findstr /i "hypervisorlaunchtype"') do set "HV=%%A"
if /i "!HV!"=="auto" (
    echo   Mode    :  [AI MODE]    Hypervisor ENABLED
    echo   Ready   :  WSL2  /  Docker  /  Ollama  /  LM Studio
) else if /i "!HV!"=="off" (
    echo   Mode    :  [LAB MODE]   Hypervisor DISABLED
    echo   Ready   :  PNETLab  /  VMware Workstation  /  GNS3
) else (
    echo   Mode    :  [UNKNOWN]    hypervisorlaunchtype = !HV!
)
exit /b


:LOG_WRITE
:: Writes a timestamped entry to HVM_changelog.log
:: Usage: call :LOG_WRITE "message"
set "DT="
for /f "tokens=2 delims==" %%A in ('wmic os get localdatetime /value 2^>nul') do set "DT=%%A"
if defined DT (
    set "TS=!DT:~0,4!-!DT:~4,2!-!DT:~6,2! !DT:~8,2!:!DT:~10,2!:!DT:~12,2!"
) else (
    for /f "tokens=*" %%A in ('powershell -NoLogo -Command "Get-Date -Format \"yyyy-MM-dd HH:mm:ss\""') do set "TS=%%A"
)
echo [!TS!]  %~1 >> "%LOGFILE%"
exit /b

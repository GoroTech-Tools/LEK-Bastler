@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install-LEK-Bastler-KI.ps1"
if errorlevel 1 (
    echo.
    echo Die Einrichtung ist fehlgeschlagen.
    pause
)

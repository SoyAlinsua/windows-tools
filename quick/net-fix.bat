@echo off
title Network Diagnostic Tool
color 0A
echo ===================================
echo     Network Diagnostic Tool
echo ===================================

net session >nul 2>&1 || (echo Please right-click and choose Run as administrator. & pause & exit /b)

choice /m "Flush the DNS cache"
if errorlevel 2 goto renew_ip
ipconfig /flushdns
if errorlevel 1 echo Flush failed.

:renew_ip
echo.
choice /m "Renew your IP address (you will go offline for a moment)"
if errorlevel 2 goto test_ping
echo Releasing IP address...
ipconfig /release >nul
echo Requesting an IP address...
ipconfig /renew >nul
if errorlevel 1 (
    echo Renew failed. Run this script again or restart the PC.
) else (
    echo IP address renewed.
)

:test_ping
echo.
echo Testing the connection...
ping -n 4 8.8.8.8 | find "TTL=" >nul
if errorlevel 1 (
    echo No reply. Check your connection, or ping may be blocked.
) else (
    echo Connection is working.
)
pause
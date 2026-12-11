@echo off
title SSH Tunnel - Do not close

:waitnet
ping -n 2 127.0.0.1 >nul 2>&1
ipconfig | findstr /i "192." >nul 2>&1
if errorlevel 1 goto waitnet

:clashcheck
netstat -an | findstr "7890.*LISTENING" >nul 2>&1
if errorlevel 1 goto waitnet

:loop
ssh -D 1080 -N -C YOUR_TUNNEL_HOST
echo Tunnel dropped. Reconnecting in 5 seconds...
timeout /t 5
goto loop   

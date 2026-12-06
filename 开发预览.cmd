@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0qa\dev_preview.ps1"
if errorlevel 1 pause

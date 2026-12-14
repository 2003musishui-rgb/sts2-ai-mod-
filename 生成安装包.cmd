@echo off
pushd "%~dp0"
powershell.exe -NoProfile -File ".\make-mod.ps1"
popd
pause

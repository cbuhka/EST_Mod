@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
if not exist ESFT.exe (echo ERROR: put these files next to ESFT.exe & pause & exit /b 1)
if not exist est_mod.gd (echo ERROR: est_mod.gd not found & pause & exit /b 1)
if exist override.cfg (
  findstr /c:"EstMod=" override.cfg >nul || (echo ERROR: another override.cfg already exists, nothing changed & pause & exit /b 1)
)
chcp 65001 >nul
set "D=%~dp0"
set "D=%D:\=/%"
>override.cfg echo [autoload]
>>override.cfg echo EstMod="*%D%est_mod.gd"
echo OK. Mod installed. Start the game, press F1.
pause

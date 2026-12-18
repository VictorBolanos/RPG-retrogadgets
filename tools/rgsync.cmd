@echo off
rem rgsync: doble clic = watch (sincroniza solo). Con argumentos: rgsync status / push / pull ...
set RGSYNC=python -I "%~dp0..\..\rgsync\rgsync.py" --project "%~dp0.."
if "%~1"=="" (
  %RGSYNC% status
  echo.
  %RGSYNC% watch
  pause
) else (
  %RGSYNC% %*
)

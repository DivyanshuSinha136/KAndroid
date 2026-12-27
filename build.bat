@echo off
rem Builds bin\kandroid.exe with the KingCobra compiler (kcs 2.10.2 or later) on Windows.
rem   set KCS=C:\path\to\kcs.exe   (or put kcs.exe on PATH)
cd /d "%~dp0"
if "%KCS%"=="" set KCS=kcs
if not exist bin mkdir bin
"%KCS%" src\main.kc -I src -O2 --target=windows -o bin\kandroid.exe
if errorlevel 1 exit /b 1
echo built bin\kandroid.exe

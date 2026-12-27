@echo off
rem Installs KAndroid on Windows: builds kandroid.exe with kcs.exe and copies it with the NDK and templates.
rem   install.bat                 -> %LOCALAPPDATA%\KAndroid  (add %LOCALAPPDATA%\KAndroid\bin to PATH)
rem   set PREFIX=C:\tools\kandroid & install.bat
setlocal
cd /d "%~dp0"
if "%PREFIX%"=="" set PREFIX=%LOCALAPPDATA%\KAndroid
if "%KCS%"=="" set KCS=kcs
"%KCS%" build --release --target=windows
if errorlevel 1 exit /b 1
if not exist "%PREFIX%\bin" mkdir "%PREFIX%\bin"
copy /y build\release\kandroid.exe "%PREFIX%\bin\kandroid.exe" >nul
if errorlevel 1 ( copy /y build\release\kandroid "%PREFIX%\bin\kandroid.exe" >nul )
if exist "%PREFIX%\ndk" rmdir /s /q "%PREFIX%\ndk"
if exist "%PREFIX%\templates" rmdir /s /q "%PREFIX%\templates"
xcopy /e /i /q /y ndk "%PREFIX%\ndk" >nul
xcopy /e /i /q /y templates "%PREFIX%\templates" >nul
copy /y LICENSE "%PREFIX%\" >nul
echo installed kandroid to %PREFIX%
echo add %PREFIX%\bin to PATH, then:  kandroid doctor

@echo off
setlocal
cd /d "%~dp0"

REM Optional arg 1 = target file size in bytes (0 or omitted = no padding)
set "TARGETSIZE=%~1"
if "%TARGETSIZE%"=="" set "TARGETSIZE=0"

set "VSDIR=C:\Program Files\Microsoft Visual Studio\18\Community"

echo [1/2] Building x64 DLL...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0gen_buildid.ps1"
call "%VSDIR%\VC\Auxiliary\Build\vcvars64.bat" >nul
cl /nologo /LD /O2 /MT /W3 payload.cpp /link /OUT:fate_payload64.dll winhttp.lib shell32.lib user32.lib
if errorlevel 1 goto :fail
if not "%TARGETSIZE%"=="0" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0pad_file.ps1" -Path fate_payload64.dll -TargetSize %TARGETSIZE%

echo [2/2] Building x86 DLL...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0gen_buildid.ps1"
call "%VSDIR%\VC\Auxiliary\Build\vcvars32.bat" >nul
cl /nologo /LD /O2 /MT /W3 payload.cpp /link /OUT:fate_payload86.dll winhttp.lib shell32.lib user32.lib
if errorlevel 1 goto :fail
if not "%TARGETSIZE%"=="0" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0pad_file.ps1" -Path fate_payload86.dll -TargetSize %TARGETSIZE%

echo.
echo Done: fate_payload64.dll  (64-bit targets)
echo       fate_payload86.dll  (32-bit targets)
if not "%TARGETSIZE%"=="0" echo Padded to %TARGETSIZE% bytes each.
exit /b 0

:fail
echo BUILD FAILED
exit /b 1

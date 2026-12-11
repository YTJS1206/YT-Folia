@echo off
setlocal
rem Build YTFolia 1.21.11 from source: apply patches, package the paperclip jar,
rem and copy the result into build-output\.
cd /d "%~dp0"

set "OUTDIR=%~dp0build-output"
set "LIBDIR=folia-server\build\libs"
set "DSTJAR=%OUTDIR%\YTFolia-1.21.11-en.jar"

echo ============================================================
echo   YTFolia 1.21.11 build
echo ============================================================
echo.

echo [1/3] applyAllPatches ...
call gradlew.bat applyAllPatches --console=plain
if errorlevel 1 goto FAIL
echo.

echo [2/3] createMojmapPaperclipJar ...
call gradlew.bat createMojmapPaperclipJar --console=plain
if errorlevel 1 goto FAIL
echo.

echo [3/3] Copy the jar to %OUTDIR%
if not exist "%OUTDIR%" mkdir "%OUTDIR%"
set "SRCJAR="
for /f "delims=" %%F in ('dir /b /o-d "%LIBDIR%\folia-paperclip-*-mojmap.jar" 2^>nul') do if not defined SRCJAR set "SRCJAR=%LIBDIR%\%%~nxF"
if not defined SRCJAR (
    echo [FAILED] no folia-paperclip-*-mojmap.jar found in %LIBDIR%
    goto FAIL
)
copy /y "%SRCJAR%" "%DSTJAR%" >nul
if errorlevel 1 goto FAIL

echo.
echo ============================================================
echo   BUILD OK
echo   Output: %DSTJAR%
echo ============================================================
exit /b 0

:FAIL
echo.
echo BUILD FAILED - see the log above.
exit /b 1

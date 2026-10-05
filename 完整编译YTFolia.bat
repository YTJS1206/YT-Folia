@echo off
chcp 936 >nul
setlocal
rem 切到本脚本所在目录（也就是 YTFolia 仓库根），不再写死会过期的绝对路径
cd /d "%~dp0"

set "OUTDIR=%~dp0YTFolia服务端"
set "LIBDIR=folia-server\build\libs"
rem SRCJAR 不写死文件名，改到下面“复制 jar”那一步按最新产物自动挑选
set DSTJAR=%OUTDIR%\YTFolia-1.21.11.jar

echo ============================================================
echo   YTFolia build script
echo ============================================================
echo.

rem ---------- Step 1: empty the output folder ----------
echo [1/4] Cleaning output folder:
echo       %OUTDIR%
if exist "%OUTDIR%" (
    del /f /s /q "%OUTDIR%\*" >nul 2>nul
    for /d %%D in ("%OUTDIR%\*") do rd /s /q "%%D" >nul 2>nul
    echo       done
) else (
    mkdir "%OUTDIR%"
    echo       folder created
)
echo.

rem ---------- Step 2: apply patches ----------
echo [2/4] applyAllPatches ...
call gradlew.bat applyAllPatches --console=plain
if errorlevel 1 goto FAIL
echo.

rem ---------- Step 3: build jar ----------
echo [3/4] createMojmapPaperclipJar ...
call gradlew.bat createMojmapPaperclipJar --console=plain
if errorlevel 1 goto FAIL
echo.

rem ---------- Step 4: copy artifact ----------
echo [4/4] Copying jar to output folder ...
rem ---------- 自动挑选最新打包出来的 paperclip jar（版本号会变，SNAPSHOT / YTFolia 都能认）----------
set "SRCJAR="
for /f "delims=" %%F in ('dir /b /o-d "%LIBDIR%\folia-paperclip-*-mojmap.jar" 2^>nul') do if not defined SRCJAR set "SRCJAR=%LIBDIR%\%%~nxF"
if not defined SRCJAR (
    echo       [失败] 在 %LIBDIR% 里找不到 folia-paperclip-*-mojmap.jar
    goto FAIL
)
echo       选用：%SRCJAR%
if not exist "%SRCJAR%" (
    echo       [FAILED] not found: %SRCJAR%
    goto FAIL
)
copy /y "%SRCJAR%" "%DSTJAR%" >nul
if errorlevel 1 goto FAIL

echo.
echo ============================================================
echo   BUILD OK
echo ============================================================
echo.
echo Output folder contents:
dir /b "%OUTDIR%"
echo.
for %%F in ("%DSTJAR%") do echo   %%~nxF   %%~zF bytes   %%~tF
echo.
echo   (YTFolia.properties is released from the jar on first server start)
echo.
echo   ------------------------------------------------------------
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format \"yyyy-MM-dd_HH:mm:ss\""') do echo   编译完成时间：%%T
echo   产物：%DSTJAR%
echo   ------------------------------------------------------------
pause
exit /b 0

:FAIL
echo.
echo ============================================================
echo   BUILD FAILED - see log above. Output folder was emptied.
echo ============================================================
pause
exit /b 1

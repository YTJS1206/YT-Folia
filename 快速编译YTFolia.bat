@echo off
chcp 936 >nul
setlocal
rem 切到本脚本所在目录（也就是 YTFolia 仓库根），不再写死会过期的绝对路径
cd /d "%~dp0"

set "OUTDIR=%~dp0YTFolia服务端"
set "LIBDIR=folia-server\build\libs"
rem SRCJAR 不写死文件名，改到下面“复制 jar”那一步按最新产物自动挑选
set DSTJAR=%OUTDIR%\YTFolia-1.21.11.jar
set PS=paper-server\src\main\java

echo ============================================================
echo   YTFolia 快速编译（跳过 applyAllPatches）
echo ============================================================
echo.
echo   原理：applyAllPatches 的产物就是 paper-server 目录。
echo   只要它已经打好补丁，直接打包即可，省 3 分钟且不需要联网。
echo.

echo [0/3] 检查 paper-server 是否已打好补丁 ...
set PATCHOK=1

findstr /c:"allowNonAsciiNames" "%PS%\com\destroystokyo\paper\profile\CraftPlayerProfile.java" >nul 2>nul || set PATCHOK=0
findstr /c:"allowNonAsciiNames" "%PS%\org\bukkit\craftbukkit\profile\CraftPlayerProfile.java" >nul 2>nul || set PATCHOK=0
findstr /c:"allowNonAsciiNames" "%PS%\io\papermc\paper\datacomponent\item\PaperResolvableProfile.java" >nul 2>nul || set PATCHOK=0
findstr /c:"addWorld(serverLevel.getWorld())" "%PS%\org\bukkit\craftbukkit\CraftServer.java" >nul 2>nul || set PATCHOK=0
findstr /c:"getResourceAsStream" "%PS%\com\destroystokyo\paper\profile\CraftPlayerProfile.java" >nul 2>nul || set PATCHOK=0
if not exist "paper-server\src\main\resources\YTFolia.properties" set PATCHOK=0

if "%PATCHOK%"=="0" (
    echo.
    echo   [中止] paper-server 没有打好补丁，直接打包会产出缺功能的 jar。
    echo.
    echo   请改用：完整编译YTFolia.bat   ^(完整版，会跑 applyAllPatches^)
    echo   完整版必须先打开 Clash Verge，否则会卡在 git fetch 上。
    echo.
    pause
    exit /b 1
)
echo       [OK] 补丁已就位
echo.

echo [1/3] 清空输出目录：%OUTDIR%
if exist "%OUTDIR%" (
    del /f /s /q "%OUTDIR%\*" >nul 2>nul
    for /d %%D in ("%OUTDIR%\*") do rd /s /q "%%D" >nul 2>nul
    echo       已清空
) else (
    mkdir "%OUTDIR%"
    echo       目录不存在，已新建
)
echo.

echo [2/3] createMojmapPaperclipJar（打包）...
call gradlew.bat createMojmapPaperclipJar --console=plain
if errorlevel 1 goto FAIL
echo.

echo [3/3] 复制 jar 到输出目录...
rem ---------- 自动挑选最新打包出来的 paperclip jar（版本号会变，SNAPSHOT / YTFolia 都能认）----------
set "SRCJAR="
for /f "delims=" %%F in ('dir /b /o-d "%LIBDIR%\folia-paperclip-*-mojmap.jar" 2^>nul') do if not defined SRCJAR set "SRCJAR=%LIBDIR%\%%~nxF"
if not defined SRCJAR (
    echo       [失败] 在 %LIBDIR% 里找不到 folia-paperclip-*-mojmap.jar
    goto FAIL
)
echo       选用：%SRCJAR%
if not exist "%SRCJAR%" (
    echo       [失败] 找不到 %SRCJAR%
    goto FAIL
)
copy /y "%SRCJAR%" "%DSTJAR%" >nul
if errorlevel 1 goto FAIL

echo.
echo ============================================================
echo   BUILD OK
echo ============================================================
echo.
echo Output folder:
dir /b "%OUTDIR%"
echo.
for %%F in ("%DSTJAR%") do echo   %%~nxF   %%~zF bytes   %%~tF
echo.
echo   提示：改了 patch 文件或删过 paper-server 时，
echo         请改用 完整编译YTFolia.bat（完整版）。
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
echo   BUILD FAILED - see log above
echo ============================================================
pause
exit /b 1

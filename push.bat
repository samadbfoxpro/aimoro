@echo off
title Sync moror to aimoror & Push to GitHub
color 0A

:: تنظیم مسیرها بر اساس پوشه فعلی (aimoror)
set "DEST_DIR=%~dp0"
if "%DEST_DIR:~-1%"=="\" set "DEST_DIR=%DEST_DIR:~0,-1%"

for %%I in ("%DEST_DIR%\..") do set "PARENT_DIR=%%~fI"
set "SRC_DIR=%PARENT_DIR%\moror"

echo ==================================================
echo   Source : %SRC_DIR%
echo   Target : %DEST_DIR%
echo ==================================================

if not exist "%SRC_DIR%" (
    echo [ERROR] Folder "moror" not found next to "aimoror"!
    pause
    exit /b
)

echo.
echo [1/4] Syncing updated files from moror to aimoror...
:: کپی فایل‌های تغییر یافته و حذف فایل‌های پاک شده، با نادیده گرفتن فایل‌های سیستمی و گیت
robocopy "%SRC_DIR%" "%DEST_DIR%" /MIR /FFT /Z /W:2 /R:2 /XD ".git" ".gradle" ".idea" ".kotlin" "backup" "scratch" "build" /XF "local.properties" "push.bat" "*.bat"

:: بررسی کد خروجی robocopy (کدهای زیر 8 به معنی موفقیت است)
if %errorlevel% geq 8 (
    echo.
    echo [ERROR] File sync failed!
    pause
    exit /b
)

echo.
echo [2/4] Staging changes in Git...
cd /d "%DEST_DIR%"
git add .

echo.
set /p commit_msg="Enter commit message (or press Enter for default): "
if "%commit_msg%"=="" set commit_msg=Sync updates from moror

echo.
echo [3/4] Committing changes...
git commit -m "%commit_msg%"

echo.
echo [4/4] Pushing to GitHub (samadbfoxpro/aimoro)...
git branch -M main
git push -u origin main

if %errorlevel% neq 0 (
    echo.
    echo [!] Push failed! Trying to sync with remote first...
    git pull origin main --rebase
    git push -u origin main
)

echo.
echo ==================================================
echo   All Done! Synced and Pushed Successfully.
echo ==================================================
pause
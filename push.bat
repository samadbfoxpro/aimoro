@echo off
title Push to GitHub - aimoro
color 0A

cd /d "%~dp0"

echo ==========================================
echo   Connecting to GitHub Repository...
echo ==========================================

if not exist ".git" (
    git init
    git branch -M main
    git remote add origin https://github.com/samadbfoxpro/aimoro.git
) else (
    git remote set-url origin https://github.com/samadbfoxpro/aimoro.git 2>nul || git remote add origin https://github.com/samadbfoxpro/aimoro.git
)

echo.
echo [1/3] Adding all new and modified files...
git add .

echo.
set /p commit_msg="Enter commit message (or press Enter for default): "
if "%commit_msg%"=="" set commit_msg=Update project files

echo.
echo [2/3] Committing changes...
git commit -m "%commit_msg%"

echo.
echo [3/3] Pushing to GitHub...
git branch -M main
git push -u origin main

if %errorlevel% neq 0 (
    echo.
    echo [!] Push failed! Trying to sync with remote first...
    git pull origin main --rebase
    git push -u origin main
)

echo.
echo ==========================================
echo   Process Finished! Press any key to exit.
echo ==========================================
pause
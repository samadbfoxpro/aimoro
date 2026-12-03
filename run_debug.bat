@echo on
title Debug Sync and Push

cd /d "%~dp0"
echo Current folder: %cd%
echo Source folder: %cd%\..\moror

if not exist "..\moror" (
    echo ERROR: Folder moror does not exist!
    pause
    exit /b
)

robocopy "..\moror" "." /MIR /FFT /XD ".git" ".gradle" ".idea" ".kotlin" "backup" "scratch" "build" /XF "local.properties" "run_debug.bat" "*.bat"
echo Robocopy exit code: %errorlevel%

git --version
if %errorlevel% neq 0 (
    echo ERROR: Git is not recognized in PATH!
    pause
    exit /b
)

git add .
git commit -m "Sync updates from moror"
git branch -M main
git push -u origin main

echo Finished.
pause
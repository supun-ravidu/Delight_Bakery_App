@echo off
echo ========================================
echo  Setting up Firebase Project
echo ========================================
echo.

cd /d "%~dp0"

echo Setting active Firebase project to: delightbakery-5eaea
echo.
call firebase use delightbakery-5eaea

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: Failed to set project!
    echo.
    echo Please run manually:
    echo   firebase login
    echo   firebase use delightbakery-5eaea
    echo.
    pause
    exit /b 1
)

echo.
echo ========================================
echo  Project set successfully!
echo ========================================
echo.
echo Now deploying Firestore rules...
echo.
call firebase deploy --only firestore:rules

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: Failed to deploy rules!
    pause
    exit /b 1
)

echo.
echo ========================================
echo  SUCCESS! Everything is set up!
echo ========================================
echo.
echo Your delivery system is now ready!
echo.
pause


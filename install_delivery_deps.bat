@echo off
echo ========================================
echo  Installing Delivery System Dependencies
echo ========================================
echo.

cd /d "%~dp0"

echo [1/3] Installing Flutter packages...
call flutter pub get

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: Failed to install packages!
    echo Please check your internet connection and try again.
    pause
    exit /b 1
)

echo.
echo [2/3] Cleaning build cache...
call flutter clean

echo.
echo [3/3] Getting packages again...
call flutter pub get

echo.
echo ========================================
echo  SUCCESS! All dependencies installed!
echo ========================================
echo.
echo Your delivery system is now ready!
echo.
echo Next steps:
echo 1. Deploy Firestore rules: firebase deploy --only firestore:rules
echo 2. Run the app: flutter run
echo.
pause


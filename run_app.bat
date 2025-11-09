@echo off
echo ========================================
echo Delight Bakery - Quick Test Script
echo ========================================
echo.

echo Step 1: Getting Flutter dependencies...
call flutter pub get
echo.

echo Step 2: Checking for google-services.json...
if exist "android\app\google-services.json" (
    echo ✓ google-services.json found!
) else (
    echo ✗ google-services.json NOT found!
    echo.
    echo Please download it from Firebase Console and place it in:
    echo android\app\google-services.json
    echo.
    pause
    exit /b 1
)
echo.

echo Step 3: Cleaning build...
call flutter clean
echo.

echo Step 4: Checking connected devices...
call flutter devices
echo.

echo ========================================
echo Ready to run! Press any key to launch app...
echo ========================================
pause

call flutter run


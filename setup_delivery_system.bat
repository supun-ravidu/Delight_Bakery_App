@echo off
echo ========================================
echo  Complete Delivery System Setup
echo ========================================
echo.

cd /d "%~dp0"

echo [Step 1/3] Installing Flutter packages...
echo.
call flutter pub get

if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Failed to install packages!
    pause
    exit /b 1
)

echo.
echo [Step 2/3] Deploying Firestore rules...
echo.
call firebase deploy --only firestore:rules

if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Failed to deploy rules!
    echo Please make sure you're logged in: firebase login
    pause
    exit /b 1
)

echo.
echo [Step 3/3] Cleaning build cache...
echo.
call flutter clean
call flutter pub get

echo.
echo ========================================
echo  SUCCESS! Setup Complete!
echo ========================================
echo.
echo Your Delivery System is ready!
echo.
echo Next: Run your app with: flutter run
echo.
echo Then:
echo 1. Login as admin (admin@gmail.com / 12345678)
echo 2. Click "Delivery Settings" button
echo 3. Configure your bakery location and fees
echo 4. Test booking a cake with delivery!
echo.
pause


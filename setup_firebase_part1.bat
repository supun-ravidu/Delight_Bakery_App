@echo off
echo ========================================
echo Delight Bakery - Firebase Setup Script
echo ========================================
echo.

echo Step 1: Installing Flutter dependencies...
cd /d "%~dp0"
call flutter pub get
if %errorlevel% neq 0 (
    echo Error: Failed to get Flutter dependencies
    pause
    exit /b 1
)
echo ✓ Dependencies installed successfully
echo.

echo Step 2: Checking Flutter doctor...
call flutter doctor
echo.

echo Step 3: Cleaning build files...
call flutter clean
echo ✓ Clean completed
echo.

echo ========================================
echo Next Steps - Firebase Console Setup:
echo ========================================
echo.
echo 1. Open browser and go to: https://console.firebase.google.com/
echo.
echo 2. Click "Add project" or "Create a project"
echo.
echo 3. Enter project name: Delight-Bakery
echo.
echo 4. Click through setup (disable Google Analytics if you want)
echo.
echo 5. Once project is created, click "Continue"
echo.
echo 6. Click the ANDROID icon to add Android app
echo.
echo 7. Enter package name: com.example.cakefac
echo.
echo 8. Download google-services.json
echo.
echo 9. Place google-services.json in: android\app\
echo.
echo 10. In Firebase Console, go to Authentication
echo     - Click "Get started"
echo     - Enable "Email/Password" method
echo.
echo 11. In Firebase Console, go to Firestore Database
echo     - Click "Create database"
echo     - Select "Start in test mode"
echo     - Choose your region
echo     - Click "Enable"
echo.
echo ========================================
echo After completing Firebase Console setup,
echo run: setup_firebase_part2.bat
echo ========================================
echo.
pause


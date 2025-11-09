@echo off
echo ========================================
echo  Deploying Firestore Rules to Firebase
echo ========================================
echo.

cd /d "%~dp0"

echo Checking Firebase login status...
call firebase projects:list >nul 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo You are not logged in to Firebase!
    echo Please run: firebase login
    echo.
    pause
    exit /b 1
)

echo.
echo Deploying Firestore security rules...
echo.
call firebase deploy --only firestore:rules

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ========================================
    echo  ERROR: Failed to deploy rules!
    echo ========================================
    echo.
    echo Possible issues:
    echo 1. Not logged into Firebase - Run: firebase login
    echo 2. Wrong project selected
    echo 3. Internet connection issue
    echo.
    pause
    exit /b 1
)

echo.
echo ========================================
echo  SUCCESS! Rules deployed to Firebase!
echo ========================================
echo.
echo Your delivery system permissions are now active!
echo.
echo The following collections are now accessible:
echo  - delivery_info (delivery tracking data)
echo  - delivery_settings (bakery configuration)
echo.
echo You can now:
echo 1. Configure delivery settings in Admin Dashboard
echo 2. Users can select delivery/pickup options
echo 3. Track deliveries in real-time
echo.
pause


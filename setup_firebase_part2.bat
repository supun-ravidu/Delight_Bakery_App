@echo off
echo ========================================
echo Delight Bakery - Firebase Setup Part 2
echo ========================================
echo.

echo Checking if google-services.json exists...
if not exist "android\app\google-services.json" (
    echo.
    echo ERROR: google-services.json not found!
    echo.
    echo Please make sure you have:
    echo 1. Downloaded google-services.json from Firebase Console
    echo 2. Placed it in: android\app\google-services.json
    echo.
    echo Current location should be:
    echo %cd%\android\app\google-services.json
    echo.
    pause
    exit /b 1
)
echo ✓ google-services.json found!
echo.

echo Installing Firebase CLI (requires Node.js)...
echo.
echo Checking if Node.js is installed...
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo.
    echo WARNING: Node.js is not installed!
    echo.
    echo Please install Node.js from: https://nodejs.org/
    echo Then run this script again.
    echo.
    echo For now, you can skip FlutterFire CLI and continue with manual setup.
    echo.
    choice /C YN /M "Continue without FlutterFire CLI"
    if errorlevel 2 exit /b 1
    goto :skip_cli
)

echo ✓ Node.js is installed
echo.

echo Installing Firebase Tools...
call npm install -g firebase-tools
echo.

echo Installing FlutterFire CLI...
call dart pub global activate flutterfire_cli
echo.

echo Adding Dart global bin to PATH...
echo Please ensure this path is in your PATH environment variable:
echo %USERPROFILE%\AppData\Local\Pub\Cache\bin
echo.

echo Logging into Firebase...
call firebase login
if %errorlevel% neq 0 (
    echo.
    echo Error: Firebase login failed
    echo Please try logging in manually
    pause
    exit /b 1
)
echo ✓ Firebase login successful
echo.

echo Configuring FlutterFire...
call flutterfire configure
if %errorlevel% neq 0 (
    echo.
    echo Warning: FlutterFire configure had issues
    echo You may need to configure manually
)
echo.

:skip_cli

echo ========================================
echo Running Flutter pub get...
echo ========================================
call flutter pub get
echo.

echo ========================================
echo Setup Complete! Testing build...
echo ========================================
echo.
echo Starting Flutter build...
call flutter build apk --debug
echo.

echo ========================================
echo All Done!
echo ========================================
echo.
echo You can now run your app with:
echo   flutter run
echo.
echo Or press any key to run it now...
pause

call flutter run


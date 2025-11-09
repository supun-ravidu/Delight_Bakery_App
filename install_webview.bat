@echo off
echo ========================================
echo  Installing webview_flutter Package
echo ========================================
echo.

cd /d "%~dp0"

echo Installing Flutter packages...
echo.
call flutter pub get

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: Failed to install packages!
    pause
    exit /b 1
)

echo.
echo ========================================
echo  SUCCESS! Package installed!
echo ========================================
echo.
echo The webview_flutter package is now ready.
echo Your embedded Google Maps will work perfectly!
echo.
echo Next: Run your app with: flutter run
echo.
pause


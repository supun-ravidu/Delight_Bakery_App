@echo off
echo ========================================
echo  DEPLOYING FIRESTORE RULES
echo  (Blog + Inventory System)
echo ========================================
echo.

cd /d "%~dp0"

echo Deploying updated Firestore security rules...
echo - Blog posts collection
echo - Ingredients collection
echo - Cake recipes collection
echo.

firebase deploy --only firestore:rules

echo.
echo ========================================
echo  DEPLOYMENT COMPLETE!
echo ========================================
echo.
echo Next steps:
echo 1. Hot reload your app (press 'r' in terminal)
echo 2. Login to admin dashboard
echo 3. Click "Manage Inventory" to add ingredients
echo 4. Click "Manage Recipes" to create cake recipes
echo.
echo Read INVENTORY_SYSTEM_GUIDE.md for detailed instructions
echo.
pause

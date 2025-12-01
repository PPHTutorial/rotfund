@echo off
echo.
echo ============================================
echo   RotFUND - Quick Build Script
echo ============================================
echo.

echo [Step 1/5] Cleaning previous builds...
flutter clean
if errorlevel 1 goto :error
echo ✓ Cleaned
echo.

echo [Step 2/5] Getting dependencies...
flutter pub get
if errorlevel 1 goto :error
echo ✓ Dependencies ready
echo.

echo [Step 3/5] Analyzing code...
flutter analyze
echo (Analysis complete - warnings are OK)
echo.

echo [Step 4/5] Cleaning Android build...
cd android
if exist gradlew.bat (
    call gradlew.bat clean
) else (
    echo Gradle wrapper not found - skipping
)
cd ..
echo.

echo [Step 5/5] Building APK (this may take a few minutes)...
flutter build apk --debug
if errorlevel 1 goto :error
echo.
echo ============================================
echo   ✓ BUILD SUCCESSFUL!
echo ============================================
echo.
echo APK Location: build\app\outputs\flutter-apk\app-debug.apk
echo.
pause
exit /b 0

:error
echo.
echo ============================================
echo   ✗ BUILD FAILED
echo ============================================
echo.
echo Check the error messages above for details.
echo Common fixes:
echo   1. Run: flutter doctor -v
echo   2. Check: android/app/google-services.json exists
echo   3. Verify: Flutter SDK is properly installed
echo.
pause
exit /b 1



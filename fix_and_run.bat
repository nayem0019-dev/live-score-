@echo off
echo ================================================
echo   Live Score App - Clean and Run
echo ================================================
echo.

echo [1/4] Cleaning Flutter build cache...
call flutter clean
echo.

echo [2/4] Cleaning Gradle cache...
cd android
call gradlew clean 2>nul || echo (gradlew not found - skipping, this is OK)
cd ..
echo.

echo [3/4] Getting Flutter packages...
call flutter pub get
echo.

echo [4/4] Running the app...
echo (Make sure your Android emulator or device is connected)
echo.
call flutter run

pause

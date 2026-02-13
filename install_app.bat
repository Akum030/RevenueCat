@echo off
SET ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk
SET PATH=%ANDROID_HOME%\platform-tools;%PATH%

echo ==================================================
echo InvestPulse - ADB Wireless Installation
echo ==================================================
echo.
echo IMPORTANT: Make sure Wireless Debugging is ON
echo and your phone is on the same WiFi network!
echo.

echo Step 1: Pairing device (if first time)...
echo When prompted, enter pairing code from phone
echo.
adb pair 172.16.15.149:37031

echo.
echo Step 2: Connecting to device...
adb connect 172.16.15.149:36553

echo.
echo Step 3: Checking connection...
adb devices

echo.
echo Step 4: Installing InvestPulse APK...
cd /d "%~dp0"
adb install -r "build\app\outputs\flutter-apk\app-release.apk"

echo.
echo ==================================================
echo Installation complete!
echo ==================================================
echo.
echo If installation failed:
echo 1. Check that Wireless Debugging is enabled
echo 2. Verify IP and ports in phone settings
echo 3. Try running this script again
echo.
pause

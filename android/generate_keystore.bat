@echo off
REM Script to generate a keystore for Android app signing (Windows)
REM Usage: generate_keystore.bat

echo ==========================================
echo Android Keystore Generator
echo ==========================================
echo.
echo This script will help you create a keystore for signing your Android app.
echo IMPORTANT: Keep the keystore file and passwords safe!
echo.

REM Default values
set KEYSTORE_NAME=upload-keystore.jks
set KEYSTORE_PATH=app\%KEYSTORE_NAME%
set KEY_ALIAS=upload
set VALIDITY_DAYS=10000

echo Default configuration:
echo   Keystore file: %KEYSTORE_PATH%
echo   Key alias: %KEY_ALIAS%
echo   Validity: %VALIDITY_DAYS% days
echo.

set /p USE_DEFAULT="Do you want to use default values? (y/n): "

if /i not "%USE_DEFAULT%"=="y" (
    set /p CUSTOM_NAME="Enter keystore filename (default: %KEYSTORE_NAME%): "
    if not "!CUSTOM_NAME!"=="" (
        set KEYSTORE_NAME=%CUSTOM_NAME%
        set KEYSTORE_PATH=app\%KEYSTORE_NAME%
    )
    
    set /p CUSTOM_ALIAS="Enter key alias (default: %KEY_ALIAS%): "
    if not "!CUSTOM_ALIAS!"=="" (
        set KEY_ALIAS=%CUSTOM_ALIAS%
    )
)

echo.
echo Generating keystore...
echo You will be prompted to enter:
echo   - Keystore password (create a strong password)
echo   - Key password (can be same as keystore password)
echo   - Your name and organizational information
echo.

keytool -genkey -v -keystore "%KEYSTORE_PATH%" -keyalg RSA -keysize 2048 -validity %VALIDITY_DAYS% -alias "%KEY_ALIAS%"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ==========================================
    echo Keystore created successfully!
    echo ==========================================
    echo.
    echo Next steps:
    echo 1. Copy key.properties.template to key.properties:
    echo    copy key.properties.template key.properties
    echo.
    echo 2. Edit key.properties and fill in:
    echo    storeFile=%KEYSTORE_PATH%
    echo    keyAlias=%KEY_ALIAS%
    echo    storePassword=YOUR_KEYSTORE_PASSWORD
    echo    keyPassword=YOUR_KEY_PASSWORD
    echo.
    echo 3. Build your release bundle:
    echo    flutter build appbundle --release
    echo.
    echo IMPORTANT: Backup your keystore file and passwords!
    echo    Location: %CD%\%KEYSTORE_PATH%
) else (
    echo.
    echo Failed to create keystore. Please check the error messages above.
    exit /b 1
)



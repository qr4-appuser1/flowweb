@echo off
setlocal

echo ========================================
echo Flutter Web S3 Deployment
echo ========================================

REM Automatically use the folder where this script is located
set "PROJECT_DIR=%~dp0"

REM Remove trailing backslash
set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"

REM S3 bucket
set "S3_BUCKET=s3://workflow-testing-v1"

echo.
echo Project:
echo %PROJECT_DIR%

echo.
echo ========================================
echo Step 1 - Building Flutter Web
echo ========================================

cd /d "%PROJECT_DIR%"

flutter clean
if errorlevel 1 goto ERROR

flutter pub get
if errorlevel 1 goto ERROR

flutter build web --release
if errorlevel 1 goto ERROR

echo.
echo ========================================
echo Step 2 - Uploading build/web to S3
echo ========================================

aws s3 sync "%PROJECT_DIR%\build\web" "%S3_BUCKET%" --delete

if errorlevel 1 goto ERROR

echo.
echo ========================================
echo DEPLOYMENT SUCCESSFUL
echo ========================================

echo.
echo S3 Bucket:
echo %S3_BUCKET%

echo.
echo ========================================
pause
exit /b 0

:ERROR
echo.
echo ========================================
echo DEPLOYMENT FAILED
echo ========================================
pause
exit /b 1
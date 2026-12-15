@echo off
cd C:\laragon\www\KostCare\backend
php artisan migrate:install
if %errorlevel% neq 0 (
    echo Migration install failed
    pause
    exit /b 1
)
php artisan migrate --force
if %errorlevel% neq 0 (
    echo Migration failed
    pause
    exit /b 1
)
echo Migrations completed successfully
pause
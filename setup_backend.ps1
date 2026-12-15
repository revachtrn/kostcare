param(
    [string]$BackendPath = "C:\laragon\www\KostCare\backend",
    [string]$DbName = "kostcare"
)

# Check if MySQL is running and database exists
Write-Host "=== Backend Setup for KostCare ===" -ForegroundColor Cyan

# 1. Check database
Write-Host "Checking database..." -ForegroundColor Yellow
$mysqlPath = "C:\laragon\bin\mysql\mysql8.0.30-winx64\bin\mysql.exe"
if (Test-Path $mysqlPath) {
    & $mysqlPath -u root -e "CREATE DATABASE IF NOT EXISTS `$dbName;` 2>&1"
    Write-Host "Database `$dbName ensured." -ForegroundColor Green
} else {
    Write-Host "MySQL not found at expected path" -ForegroundColor Red
}

# 2. Run Laravel migrations
Write-Host "Running migrations..." -ForegroundColor Yellow
Set-Location $BackendPath
& $BackendPath\artisan migrate:install 2>&1
& $BackendPath\artisan migrate:fresh --seed 2>&1

Write-Host "=== Setup Complete ===" -ForegroundColor Cyan
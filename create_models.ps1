param(
    [string]$BackendPath = "C:\laragon\www\KostCare\backend"
)

Write-Host "=== Creating Laravel Models and Migrations ===" -ForegroundColor Cyan

# Change to backend directory
Set-Location $BackendPath

# 1. Create Kos model and migration
Write-Host "Creating Kos model and migration..." -ForegroundColor Yellow
& "$BackendPath\artisan" make:model Kos -m 2>&1

# 2. Create Service model and migration
Write-Host "Creating Service model and migration..." -ForegroundColor Yellow
& "$BackendPath\artisan" make:model Service -m 2>&1

# 3. Create Order model and migration
Write-Host "Creating Order model and migration..." -ForegroundColor Yellow
& "$BackendPath\artisan" make:model Order -m 2>&1

Write-Host "=== Models Created ===" -ForegroundColor Cyan
@echo off
cd C:\laragon\www\KostCare\backend
php artisan route:list --path=api 2>&1 | find "api"
@echo off
cd C:\laragon\www\KostCare\backend\public
echo Testing API accessibility...
echo.
echo 1. Testing 127.0.0.1...
curl -s -X POST http://127.0.0.1:8000/auth/register -H "Content-Type: application/json" -d "{\"name\":\"Test\",\"email\":\"test@example.com\",\"password\":\"password123\",\"password_confirmation\":\"password123\"}" > response.txt
type response.txt
echo.
echo 2. Testing 192.168.1.29...
curl -s -X POST http://192.168.1.29:8000/auth/register -H "Content-Type: application/json" -d "{\"name\":\"Test\",\"email\":\"test@example.com\",\"password\":\"password123\",\"password_confirmation\":\"password123\"}" > response2.txt
type response2.txt
echo.
del response.txt response2.txt
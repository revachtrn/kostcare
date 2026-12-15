# Verify Laravel server is running
$url = "http://192.168.1.29:8000/api/kos"
Write-Host "Testing URL: $url" -ForegroundColor Cyan

try {
    $result = Invoke-RestMethod -Uri $url -Method Get -TimeoutSec 5
    Write-Host "SUCCESS: Server response received" -ForegroundColor Green
    Write-Host "Response: $result" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Cannot connect to server" -ForegroundColor Red
    Write-Host "Details: $_" -ForegroundColor Red
}
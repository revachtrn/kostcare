$mysql = "C:\laragon\bin\mysql\mysql8.0.30-winx64\bin\mysql.exe"
$cmd = "$mysql -u root kostcare -e 'SHOW TABLES;'"
Write-Host "Running: $cmd" -ForegroundColor Cyan
Invoke-Expression $cmd 2>&1
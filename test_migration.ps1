# Test if migrations work
$backendPath = "C:\laragon\www\KostCare\backend"

Write-Host "Running migrations..." -ForegroundColor Yellow

# Try running with full path and no redirection issues
$cmd = "C:\laragon\www\KostCare\backend\artisan migrate:install"
Write-Host "Command: $cmd" -ForegroundColor Green

$process = New-Object System.Diagnostics.Process
$process.StartInfo.FileName = "cmd.exe"
$process.StartInfo.Arguments = "/C $cmd"
$process.StartInfo.RedirectStandardOutput = $true
$process.StartInfo.RedirectStandardError = $true
$process.StartInfo.UseShellExecute = $false
$process.Start()

$output = $process.StandardOutput.ReadToEnd()
$error = $process.StandardError.ReadToEnd()

Write-Host "STDOUT: $output" -ForegroundColor Cyan
Write-Host "STDERR: $error" -ForegroundColor Red

$process.WaitForExit()
Write-Host "Exit code: $($process.ExitCode)" -ForegroundColor Cyan
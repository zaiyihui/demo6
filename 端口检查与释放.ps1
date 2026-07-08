$ports = @("8086", "5056")

foreach ($port in $ports) {
    $connections = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($connections -and $connections.State -contains 'Listen') {
        foreach ($conn in $connections) {
            if ($conn.State -eq 'Listen') {
                $procId = $conn.OwningProcess
                try {
                    $process = Get-Process -Id $procId -ErrorAction Stop
                    Write-Host "Port $port is occupied by: $($process.Name) (PID: $procId)" -ForegroundColor Yellow
                }
                catch {
                    Write-Host "Port $port is occupied by unknown process (PID: $procId)" -ForegroundColor Yellow
                }
                Write-Host "Killing process $procId..." -ForegroundColor Red
                Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
                Write-Host "Port $port released" -ForegroundColor Green
            }
        }
    }
    else {
        Write-Host "Port $port is not occupied" -ForegroundColor Green
    }
}

Write-Host "`nPort check completed." -ForegroundColor Cyan
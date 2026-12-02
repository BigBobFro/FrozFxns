## Kill AMD External Events Utility service

# Stop and disable a Windows service in PowerShell
# Usage: Run as Administrator

param(
    [Parameter(Mandatory = $true)]
    [string]$ServiceName = "AMD External Events Utility",  # The service's short name (not display name)

    [string]$ComputerName = $env:COMPUTERNAME  # Defaults to local machine
)

try {
    # Check if the service exists
    $service = Get-Service -Name $ServiceName -ComputerName $ComputerName -ErrorAction Stop

    Write-Host "Found service '$ServiceName' on $ComputerName. Status: $($service.Status)" -ForegroundColor Cyan

    # Stop the service if running
    if ($service.Status -ne 'Stopped') {
        Write-Host "Stopping service..." -ForegroundColor Yellow
        Stop-Service -Name $ServiceName -ComputerName $ComputerName -Force -ErrorAction Stop
        Write-Host "Service stopped successfully." -ForegroundColor Green
    } else {
        Write-Host "Service is already stopped." -ForegroundColor Gray
    }

    # Disable the service
    Write-Host "Disabling service startup..." -ForegroundColor Yellow
    Set-Service -Name $ServiceName -ComputerName $ComputerName -StartupType Disabled -ErrorAction Stop
    Write-Host "Service disabled successfully." -ForegroundColor Green

} catch {
    Write-Host "Error: $_" -ForegroundColor Red
}


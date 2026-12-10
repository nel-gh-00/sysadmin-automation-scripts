<#
.SYNOPSIS
    Windows Service Audit and Management Utility
.DESCRIPTION
    Queries system services, filters running processes, inspects startup types,
    and handles conditional service termination for monitoring and administration.
#>

# 1. Audit Running Services
$services = Get-Service
$totalCount = $services.Length
$runningCount = 0

foreach ($svc in $services) {
    if ($svc.Status -eq "Running") {
        $runningCount++
        Write-Output "Active Service: $($svc.Name)"
    }
}
Write-Host "Summary: $runningCount running services out of $totalCount total." -ForegroundColor Green

# 2. Filter Running Services in Table Format
Get-Service | Where-Object { $_.Status -eq 'Running' } | Format-Table Name, DisplayName, Status -AutoSize

# 3. Identify Disabled Services
foreach ($svc in $services) {
    if ($svc.StartType -eq "Disabled") {
        Write-Host "Disabled Service: $($svc.Name)" -ForegroundColor Yellow
    }
}

# 4. Conditional Stop for Specific Service
$targetService = "W32Time"
foreach ($svc in $services) {
    if ($svc.Name -eq $targetService -and $svc.Status -eq "Running") {
        Write-Host "Stopping target service $targetService..." -ForegroundColor Cyan
        Stop-Service -Name $targetService -Force
    }
}

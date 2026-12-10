<#
.SYNOPSIS
    Automated Windows DHCP Scope and Security Configuration
.DESCRIPTION
    Provisions a DHCP scope, sets gateway and DNS option values, configures 
    exclusion ranges, assigns static MAC reservations, and applies MAC blocking filters.
#>

param (
    [string]$ScopeName = "CorporateScope",
    [string]$StartRange = "10.10.30.10",
    [string]$EndRange = "10.10.30.100",
    [string]$SubnetMask = "255.255.255.0",
    [string]$ScopeId = "10.10.30.0",
    [string]$RouterIP = "10.10.30.1",
    [string]$DnsServerIP = "10.10.20.250",
    [string]$WebServerIP = "10.10.30.20",
    [string]$WebServerMAC = "34-d2-e4-fe-aa-a0",
    [string]$ExclusionStart = "10.10.30.40",
    [string]$ExclusionEnd = "10.10.30.50",
    [string]$DenyListFile = ".\denied-macs.txt"
)

try {
    $existingScope = Get-DhcpServerv4Scope -ScopeId $ScopeId -ErrorAction SilentlyContinue
    if (-not $existingScope) {
        Write-Host "Creating scope '$ScopeName' ($StartRange - $EndRange)..." -ForegroundColor Cyan
        Add-DhcpServerv4Scope -Name $ScopeName -StartRange $StartRange -EndRange $EndRange -SubnetMask $SubnetMask -State Active
    } else {
        Write-Host "Scope $ScopeId already exists." -ForegroundColor Yellow
    }

    Write-Host "Configuring gateway ($RouterIP) and DNS ($DnsServerIP)..." -ForegroundColor Cyan
    Set-DhcpServerv4OptionValue -ScopeId $ScopeId -Router $RouterIP -DnsServer $DnsServerIP

    Write-Host "Adding exclusion range ($ExclusionStart - $ExclusionEnd)..." -ForegroundColor Cyan
    Add-DhcpServerv4ExclusionRange -ScopeId $ScopeId -StartRange $ExclusionStart -EndRange $ExclusionEnd -ErrorAction SilentlyContinue

    Write-Host "Creating static reservation for Web Server ($WebServerIP -> $WebServerMAC)..." -ForegroundColor Cyan
    Add-DhcpServerv4Reservation -ScopeId $ScopeId -IPAddress $WebServerIP -ClientId $WebServerMAC -Name "WebServer-Reservation" -ErrorAction SilentlyContinue

    if (Test-Path -Path $DenyListFile) {
        $macs = Get-Content -Path $DenyListFile
        foreach ($mac in $macs) {
            if ($mac -ne "") {
                Write-Host "Applying deny filter for MAC: $mac" -ForegroundColor Yellow
                Add-DhcpServerv4Filter -List Deny -MacAddress $mac -Description "Blocked via security policy" -ErrorAction SilentlyContinue
            }
        }
    } else {
        Write-Host "Deny list file not found. Skipping MAC filters." -ForegroundColor Yellow
    }

    Write-Host "DHCP configuration completed successfully." -ForegroundColor Green
}
catch {
    Write-Error "Error during DHCP configuration: $($_.Exception.Message)"
    exit 1
}

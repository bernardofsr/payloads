```powershell
<#
.SYNOPSIS
    Basic Windows Reconnaissance

.DESCRIPTION
    Performs non-invasive Windows system reconnaissance.
    Collects host, user, domain, network, process and security
    configuration information.

    No persistence, exploitation, credential access or data exfiltration.

.AUTHOR
    Civis Intelligence

.VERSION
    1.0
#>

$ErrorActionPreference = "SilentlyContinue"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "       WINDOWS RECONNAISSANCE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. System Information
Write-Host "`n[+] SYSTEM INFORMATION" -ForegroundColor Green

$Computer = Get-CimInstance Win32_ComputerSystem
$OS = Get-CimInstance Win32_OperatingSystem

[PSCustomObject]@{
    Hostname       = $Computer.Name
    Manufacturer   = $Computer.Manufacturer
    Model          = $Computer.Model
    Domain         = $Computer.Domain
    DomainJoined   = $Computer.PartOfDomain
    OS             = $OS.Caption
    Version        = $OS.Version
    Build          = $OS.BuildNumber
    Architecture   = $OS.OSArchitecture
    LastBoot       = $OS.LastBootUpTime
} | Format-List

# 2. Current User
Write-Host "[+] USER INFORMATION" -ForegroundColor Green

whoami.exe
whoami.exe /groups

# 3. Network Information
Write-Host "`n[+] NETWORK INFORMATION" -ForegroundColor Green

Get-NetIPConfiguration |
    Format-Table InterfaceAlias, IPv4Address, IPv4DefaultGateway

# 4. DNS Configuration
Write-Host "`n[+] DNS CONFIGURATION" -ForegroundColor Green

Get-DnsClientServerAddress |
    Format-Table InterfaceAlias, ServerAddresses

# 5. Running Processes
Write-Host "`n[+] RUNNING PROCESSES" -ForegroundColor Green

Get-Process |
    Sort-Object CPU -Descending |
    Select-Object -First 15 Name, Id, CPU |
    Format-Table -AutoSize

# 6. Installed Security Products
Write-Host "`n[+] SECURITY PRODUCTS" -ForegroundColor Green

Get-CimInstance -Namespace root/SecurityCenter2 `
    -ClassName AntiVirusProduct |
    Select-Object displayName, productState |
    Format-Table -AutoSize

# 7. Windows Defender Status
Write-Host "`n[+] WINDOWS DEFENDER STATUS" -ForegroundColor Green

if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {
    Get-MpComputerStatus |
        Select-Object AntivirusEnabled,
                      RealTimeProtectionEnabled,
                      BehaviorMonitorEnabled,
                      IoavProtectionEnabled,
                      AntivirusSignatureLastUpdated |
        Format-List
}

# 8. Local Administrators
Write-Host "`n[+] LOCAL ADMINISTRATORS" -ForegroundColor Green

Get-LocalGroupMember -Group "Administrators" |
    Select-Object Name, ObjectClass, PrincipalSource |
    Format-Table -AutoSize

# 9. Firewall Profiles
Write-Host "`n[+] WINDOWS FIREWALL" -ForegroundColor Green

Get-NetFirewallProfile |
    Select-Object Name, Enabled, DefaultInboundAction,
                  DefaultOutboundAction |
    Format-Table -AutoSize

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " RECONNAISSANCE COMPLETED" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
```

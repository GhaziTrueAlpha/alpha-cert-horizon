<#
.SYNOPSIS
Scans Windows certificate stores and alarms when certificates enter the expiry horizon.
.DESCRIPTION
Exit codes: 0 when nothing expired or critical, 1 when a certificate is Critical, 2 when any certificate is Expired. Use -NoFail for reporting-only runs.
.EXAMPLE
pwsh ./CertHorizon.ps1 -ThresholdDays 21 -Format Json
#>
[CmdletBinding()]
param(
    [ValidateRange(0, 3650)][int]$ThresholdDays = 30,
    [ValidateRange(1, 3650)][int]$CriticalDays = 7,
    [ValidateSet('LocalMachine', 'CurrentUser')][string[]]$Stores = @('LocalMachine', 'CurrentUser'),
    [ValidateSet('Table', 'Json', 'Csv')][string]$Format = 'Table',
    [switch]$All,
    [datetime]$Now = [datetime]::UtcNow,
    [switch]$NoFail
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'src/CertHorizon.psm1') -Force
$rows = @(Get-CertExpiryReport -ThresholdDays $ThresholdDays -CriticalDays $CriticalDays -Stores $Stores -IncludeAll:$All -Now $Now | Sort-Object DaysLeft, Store, Subject)
if ($Format -eq 'Json') {
    if ($rows.Count -eq 0) { '[]' } else { ConvertTo-Json -InputObject $rows -Depth 3 }
} elseif ($Format -eq 'Csv') {
    if ($rows.Count -eq 0) { 'Store,Subject,Issuer,NotBefore,NotAfter,DaysLeft,Status,DnsNames,Thumbprint' } else { $rows | ConvertTo-Csv -NoTypeInformation }
} elseif ($rows.Count -eq 0) {
    Write-Output ('CertHorizon: 0 certificates within ' + $ThresholdDays + ' days.')
} else {
    $rows | Format-Table -AutoSize Store, DaysLeft, Status, Subject, DnsNames | Out-String -Width 240
}
if ($NoFail) { exit 0 }
if (@($rows | Where-Object Status -eq 'Expired').Count -gt 0) { exit 2 }
if (@($rows | Where-Object Status -eq 'Critical').Count -gt 0) { exit 1 }
exit 0

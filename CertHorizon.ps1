[CmdletBinding()]
param(
    [ValidateRange(0, 3650)][int]$ThresholdDays = 30,
    [ValidateSet('LocalMachine', 'CurrentUser')][string[]]$Stores = @('LocalMachine', 'CurrentUser'),
    [ValidateSet('Table', 'Json', 'Csv')][string]$Format = 'Table',
    [switch]$All,
    [datetime]$Now = [datetime]::UtcNow
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'src/CertHorizon.psm1') -Force
$rows = @(Get-CertExpiryReport -ThresholdDays $ThresholdDays -Stores $Stores -IncludeAll:$All -Now $Now | Sort-Object DaysLeft, Store, Subject)
if ($Format -eq 'Json') {
    if ($rows.Count -eq 0) { '[]' } else { ConvertTo-Json -InputObject $rows -Depth 3 }
} elseif ($Format -eq 'Csv') {
    if ($rows.Count -eq 0) { 'Store,Subject,Issuer,NotBefore,NotAfter,DaysLeft,Status,DnsNames,Thumbprint' } else { $rows | ConvertTo-Csv -NoTypeInformation }
} elseif ($rows.Count -eq 0) {
    Write-Output ('CertHorizon: 0 certificates within ' + $ThresholdDays + ' days.')
} else {
    $rows | Format-Table -AutoSize Store, DaysLeft, Status, Subject, DnsNames | Out-String -Width 240
}
exit 0

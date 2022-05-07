[CmdletBinding()]
param(
    [ValidateRange(0, 3650)][int]$ThresholdDays = 30,
    [ValidateSet('LocalMachine', 'CurrentUser')][string[]]$Stores = @('LocalMachine', 'CurrentUser'),
    [switch]$All,
    [datetime]$Now = [datetime]::UtcNow
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'src/CertHorizon.psm1') -Force
$rows = @(Get-CertExpiryReport -ThresholdDays $ThresholdDays -Stores $Stores -IncludeAll:$All -Now $Now | Sort-Object DaysLeft, Store, Subject)
if ($rows.Count -eq 0) {
    Write-Output ('CertHorizon: 0 certificates within ' + $ThresholdDays + ' days.')
} else {
    $rows | Format-Table -AutoSize Store, DaysLeft, Status, Subject, DnsNames | Out-String -Width 240
}
exit 0

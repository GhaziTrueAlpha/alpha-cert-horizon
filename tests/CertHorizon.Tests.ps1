Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'src/CertHorizon.psm1') -Force

$script:Passed = 0
function Assert-Equal {
    param($Actual, $Expected, [string]$Label)
    if ($Actual -ne $Expected) { throw ('FAIL ' + $Label + ': expected <' + $Expected + '> got <' + $Actual + '>') }
    $script:Passed++
}

function New-TestCert {
    param([string]$DnsName, [int]$NotBeforeDays, [int]$NotAfterDays, [switch]$San)
    $rsa = [System.Security.Cryptography.RSA]::Create(2048)
    $req = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new('CN=' + $DnsName, $rsa, [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
    if ($San) {
        $builder = [System.Security.Cryptography.X509Certificates.SubjectAlternativeNameBuilder]::new()
        $builder.AddDnsName($DnsName)
        $builder.AddDnsName('ALT.' + $DnsName.ToUpperInvariant())
        $builder.AddDnsName('alt.' + $DnsName)
        $req.CertificateExtensions.Add($builder.Build())
    }
    return $req.CreateSelfSigned([DateTimeOffset]::UtcNow.AddDays($NotBeforeDays), [DateTimeOffset]::UtcNow.AddDays($NotAfterDays))
}

$now = [datetime]::UtcNow
$expired = New-TestCert -DnsName 'expired.test' -NotBeforeDays -30 -NotAfterDays -2 -San
$critical = New-TestCert -DnsName 'critical.test' -NotBeforeDays -1 -NotAfterDays 3 -San
$warning = New-TestCert -DnsName 'warning.test' -NotBeforeDays -1 -NotAfterDays 20 -San
$ok = New-TestCert -DnsName 'ok.test' -NotBeforeDays -1 -NotAfterDays 90
$pending = New-TestCert -DnsName 'pending.test' -NotBeforeDays 5 -NotAfterDays 40
$row = ConvertTo-CertRow -Certificate $expired -Now $now -ThresholdDays 30
Assert-Equal $row.Status 'Expired' 'expired status'
Assert-Equal ($row.DaysLeft -lt 0) $true 'expired days negative'
Assert-Equal $row.DnsNames 'alt.expired.test;expired.test' 'SANs sorted, lowercased, deduped'
Assert-Equal (ConvertTo-CertRow -Certificate $critical -Now $now -ThresholdDays 30).Status 'Critical' 'critical status'
Assert-Equal (ConvertTo-CertRow -Certificate $warning -Now $now -ThresholdDays 30).Status 'Warning' 'warning status'
Assert-Equal (ConvertTo-CertRow -Certificate $warning -Now $now -ThresholdDays 30 -CriticalDays 25).Status 'Critical' 'critical override'
Assert-Equal (ConvertTo-CertRow -Certificate $ok -Now $now -ThresholdDays 30).Status 'Ok' 'ok status'
Assert-Equal (ConvertTo-CertRow -Certificate $ok -Now $now -ThresholdDays 100).Status 'Warning' 'wider horizon warns'
Assert-Equal (ConvertTo-CertRow -Certificate $pending -Now $now -ThresholdDays 30).Status 'Pending' 'not-yet-valid status'
Assert-Equal @(Get-CertDnsNames -Certificate $ok).Count 0 'empty SAN'
Write-Host ('CertHorizon tests passed: ' + $script:Passed + ' assertions')

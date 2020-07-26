Set-StrictMode -Version Latest

function Get-CertDnsNames {
    param([Parameter(Mandatory)][System.Security.Cryptography.X509Certificates.X509Certificate2]$Certificate)
    $names = [System.Collections.Generic.List[string]]::new()
    foreach ($ext in $Certificate.Extensions) {
        if ($ext -isnot [System.Security.Cryptography.X509Certificates.X509SubjectAlternativeNameExtension]) { continue }
        foreach ($dns in $ext.EnumerateDnsNames()) {
            if (-not [string]::IsNullOrWhiteSpace($dns) -and -not $names.Contains($dns.Trim())) {
                $names.Add($dns.Trim())
            }
        }
    }
    return $names.ToArray()
}

function ConvertTo-CertRow {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][System.Security.Cryptography.X509Certificates.X509Certificate2]$Certificate,
        [Parameter(Mandatory)][datetime]$Now,
        [ValidateRange(0, 3650)][int]$ThresholdDays = 30,
        [string]$StoreName = 'Unknown'
    )
    $utcNow = $Now.ToUniversalTime()
    $notBefore = $Certificate.NotBefore.ToUniversalTime()
    $notAfter = $Certificate.NotAfter.ToUniversalTime()
    $daysLeft = [int][math]::Floor(($notAfter - $utcNow).TotalDays)
    if ($notAfter -lt $utcNow) { $status = 'Expired' }
    elseif ($daysLeft -le $ThresholdDays) { $status = 'Warning' }
    else { $status = 'Ok' }
    $dns = @(Get-CertDnsNames -Certificate $Certificate)
    [pscustomobject]@{
        Store      = $StoreName
        Subject    = $Certificate.Subject
        Issuer     = $Certificate.Issuer
        NotBefore  = $notBefore.ToString('yyyy-MM-ddTHH:mm:ssZ')
        NotAfter   = $notAfter.ToString('yyyy-MM-ddTHH:mm:ssZ')
        DaysLeft   = $daysLeft
        Status     = $status
        DnsNames   = ($dns -join ';')
        Thumbprint = $Certificate.Thumbprint
    }
}

Export-ModuleMember -Function Get-CertDnsNames, ConvertTo-CertRow

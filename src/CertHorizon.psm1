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

Export-ModuleMember -Function Get-CertDnsNames

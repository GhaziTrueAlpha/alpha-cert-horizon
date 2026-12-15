Set-StrictMode -Version Latest

function Get-CertDnsNames {
    param([Parameter(Mandatory)][System.Security.Cryptography.X509Certificates.X509Certificate2]$Certificate)
    $names = [System.Collections.Generic.List[string]]::new()
    foreach ($ext in $Certificate.Extensions) {
        if ($ext -isnot [System.Security.Cryptography.X509Certificates.X509SubjectAlternativeNameExtension]) { continue }
        try {
            foreach ($dns in $ext.EnumerateDnsNames()) {
                $clean = $dns.Trim().ToLowerInvariant()
                if ($clean.Length -gt 0 -and -not $names.Contains($clean)) { $names.Add($clean) }
            }
        } catch {
            Write-Verbose ('Skipping unreadable SAN extension: ' + $_.Exception.Message)
        }
    }
    $sorted = $names.ToArray()
    [Array]::Sort($sorted, [System.StringComparer]::Ordinal)
    return $sorted
}

function ConvertTo-CertRow {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][System.Security.Cryptography.X509Certificates.X509Certificate2]$Certificate,
        [Parameter(Mandatory)][datetime]$Now,
        [ValidateRange(0, 3650)][int]$ThresholdDays = 30,
        [ValidateRange(1, 3650)][int]$CriticalDays = 7,
        [string]$StoreName = 'Unknown'
    )
    $utcNow = $Now.ToUniversalTime()
    $notBefore = $Certificate.NotBefore.ToUniversalTime()
    $notAfter = $Certificate.NotAfter.ToUniversalTime()
    $daysLeft = [int][math]::Floor(($notAfter - $utcNow).TotalDays)
    $critical = [math]::Min($CriticalDays, $ThresholdDays)
    if ($notBefore -gt $utcNow) { $status = 'Pending' }
    elseif ($notAfter -lt $utcNow) { $status = 'Expired' }
    elseif ($daysLeft -le $critical) { $status = 'Critical' }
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

function Get-CertExpiryReport {
    [CmdletBinding()]
    param(
        [ValidateRange(0, 3650)][int]$ThresholdDays = 30,
        [ValidateRange(1, 3650)][int]$CriticalDays = 7,
        [string[]]$Stores = @('LocalMachine', 'CurrentUser'),
        [switch]$IncludeAll,
        [datetime]$Now = [datetime]::UtcNow
    )
    if (-not (Test-Path -LiteralPath 'Cert:')) { throw 'Certificate provider (Cert:) is unavailable on this host.' }
    foreach ($name in $Stores) {
        $root = Join-Path -Path 'Cert:' -ChildPath $name
        if (-not (Test-Path -LiteralPath $root)) { Write-Verbose ('Store root missing: ' + $root); continue }
        $storeDirs = @(Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue | Where-Object PSIsContainer)
        foreach ($dir in $storeDirs) {
            $certs = @(Get-ChildItem -LiteralPath $dir.PSPath -ErrorAction SilentlyContinue)
            foreach ($cert in $certs) {
                if ($cert -isnot [System.Security.Cryptography.X509Certificates.X509Certificate2]) { continue }
                $label = $name + '/' + $dir.PSChildName
                $row = ConvertTo-CertRow -Certificate $cert -Now $Now -ThresholdDays $ThresholdDays -CriticalDays $CriticalDays -StoreName $label
                if ($IncludeAll -or $row.Status -ne 'Ok') { $row }
            }
        }
    }
}

Export-ModuleMember -Function Get-CertDnsNames, ConvertTo-CertRow, Get-CertExpiryReport

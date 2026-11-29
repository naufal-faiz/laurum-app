param([switch]$Regenerate)

$ErrorActionPreference = 'Stop'
$directory = Join-Path $env:TEMP 'laurum-auth-staging/tls'
New-Item -ItemType Directory -Force $directory | Out-Null
$caPath = Join-Path $directory 'ca.pem'
$certPath = Join-Path $directory 'server.pem'
$keyPath = Join-Path $directory 'server-key.pem'
if ($Regenerate -or !(Test-Path $caPath) -or !(Test-Path $certPath) -or !(Test-Path $keyPath)) {
    $now = [DateTimeOffset]::UtcNow
    $hash = [System.Security.Cryptography.HashAlgorithmName]::SHA256
    $padding = [System.Security.Cryptography.RSASignaturePadding]::Pkcs1
    $rootKey = [System.Security.Cryptography.RSA]::Create(2048)
    $leafKey = [System.Security.Cryptography.RSA]::Create(2048)
    try {
        $root = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new(
            'CN=Laurum Local Staging CA', $rootKey, $hash, $padding)
        $root.CertificateExtensions.Add(
            [System.Security.Cryptography.X509Certificates.X509BasicConstraintsExtension]::new(
                $true, $true, 0, $true))
        $root.CertificateExtensions.Add(
            [System.Security.Cryptography.X509Certificates.X509KeyUsageExtension]::new(
                [System.Security.Cryptography.X509Certificates.X509KeyUsageFlags]::KeyCertSign, $true))
        $root.CertificateExtensions.Add(
            [System.Security.Cryptography.X509Certificates.X509SubjectKeyIdentifierExtension]::new(
                $root.PublicKey, $false))
        $ca = $root.CreateSelfSigned($now.AddMinutes(-5), $now.AddDays(30))
        $leaf = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new(
            'CN=127.0.0.1', $leafKey, $hash, $padding)
        $san = [System.Security.Cryptography.X509Certificates.SubjectAlternativeNameBuilder]::new()
        $san.AddIpAddress([System.Net.IPAddress]::Loopback)
        $leaf.CertificateExtensions.Add($san.Build())
        $leaf.CertificateExtensions.Add(
            [System.Security.Cryptography.X509Certificates.X509AuthorityKeyIdentifierExtension]::CreateFromCertificate(
                $ca, $true, $false))
        $serial = [System.Security.Cryptography.RandomNumberGenerator]::GetBytes(16)
        $cert = $leaf.Create($ca, $now.AddMinutes(-5), $now.AddDays(29), $serial)
        $ca.ExportCertificatePem() | Set-Content $caPath -Encoding ascii
        $cert.ExportCertificatePem() | Set-Content $certPath -Encoding ascii
        $leafKey.ExportPkcs8PrivateKeyPem() | Set-Content $keyPath -Encoding ascii
    } finally {
        $rootKey.Dispose()
        $leafKey.Dispose()
    }
}
python (Join-Path $PSScriptRoot 'staging-https.py') $directory
exit $LASTEXITCODE

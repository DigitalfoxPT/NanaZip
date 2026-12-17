$ErrorActionPreference = 'Stop'
if (!$env:NANAZIP_SIGNING_PFX) { throw 'Missing NANAZIP_SIGNING_PFX' }
$certificate = [Security.Cryptography.X509Certificates.X509Certificate2]::new(
    [Convert]::FromBase64String($env:NANAZIP_SIGNING_PFX), '',
    [Security.Cryptography.X509Certificates.X509KeyStorageFlags]::PersistKeySet)
if (!$certificate.HasPrivateKey -or $certificate.Subject -ne 'CN=Bruno Faria' -or
    $certificate.Thumbprint -ne 'E81595A4ACF999A59484C9EC485593386DB049C7' -or
    $certificate.NotAfter -le (Get-Date)) { throw 'Unexpected signing identity or expired key' }
$certificate

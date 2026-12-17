[CmdletBinding()]
param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$base = Join-Path $env:LOCALAPPDATA 'DigitalfoxPT\NanaZipUpdater'
$null = New-Item -ItemType Directory -Force -Path $base
function Write-Status($Message) {
    $line = "$(Get-Date -Format o) $Message"
    Add-Content -LiteralPath (Join-Path $base 'update.log') -Value $line -Encoding UTF8
    Write-Output $line
}
function Test-Bundle($Path, $Version) {
    $signature = Get-AuthenticodeSignature -LiteralPath $Path
    if ($signature.Status -ne 'Valid') { throw "Invalid signature: $($signature.Status)" }
    $pin = '1C96645DA6F7C6243BDCE57B9FFFD52DC100FFC873924C01B3A1071DFE781FB2'
    # The last release before the permanent signing key is allowed only by exact hash.
    if ($Version -eq '7.0.1882.0' -and (Get-FileHash $Path).Hash -eq '116D18C7F5B53FDF429C94B898A325A9A86D3496337E41BF17BAAACAD9121226') {
        $pin = 'DDFB93C51E41D2DDFEC7A8FB604761963F8C0612D972DFCBFF6DC37A07F20831'
    }
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $actual = [BitConverter]::ToString($sha.ComputeHash($signature.SignerCertificate.RawData)).Replace('-','') }
    finally { $sha.Dispose() }
    if ($actual -ne $pin) { throw 'Unexpected signing certificate' }
    $zip = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $reader = [IO.StreamReader]::new($zip.GetEntry('AppxMetadata/AppxBundleManifest.xml').Open())
        try { [xml]$manifest = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $id = $manifest.Bundle.Identity
        if ($id.Name -cne 'BrunoFaria.NanaZip' -or $id.Publisher -cne 'CN=Bruno Faria' -or $id.Version -ne $Version) {
            throw 'Unexpected bundle identity or version'
        }
    } finally { $zip.Dispose() }
}
$temp = $null
try {
    $app = Get-AppxPackage -Name BrunoFaria.NanaZip
    if (!$app) { Write-Status 'NanaZip is not installed. Skipping.'; return }
    if ($app.PackageFamilyName -ne 'BrunoFaria.NanaZip_zys38ts0m2fy2') { throw 'Unexpected installed package' }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $repo = 'DigitalfoxPT/NanaZip'
    $release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -TimeoutSec 60
    if ($release.draft -or $release.prerelease -or $release.tag_name -cnotmatch '^v(\d+\.\d+\.\d+\.\d+)-bf\d+$') {
        throw 'Unexpected release channel or tag'
    }
    $version = $Matches[1]
    if ([version]$version -le [version]$app.Version) { Write-Status "Up to date: $($app.Version)"; return }
    $name = "NanaZip_$($version)_Installer.zip"
    $asset = @($release.assets | Where-Object name -CEQ $name)
    if ($asset.Count -ne 1 -or $asset[0].digest -notmatch '^sha256:[a-f0-9]{64}$') { throw 'Missing release asset or digest' }
    $temp = Join-Path $base ([guid]::NewGuid().ToString())
    $null = New-Item -ItemType Directory -Path $temp
    $archive = Join-Path $temp $name
    Invoke-WebRequest "https://github.com/$repo/releases/download/$($release.tag_name)/$name" -UseBasicParsing -OutFile $archive -TimeoutSec 300
    if ("sha256:$((Get-FileHash $archive).Hash)" -ne $asset[0].digest) { throw 'Invalid installer hash' }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($archive)
    try {
        $filename = "NanaZip_$version.msixbundle"
        $bundle = Join-Path $temp $filename
        $entry = $zip.GetEntry($filename)
        if (!$entry -or $entry.Length -gt 512MB) { throw 'Invalid bundle entry' }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$bundle)
    } finally { $zip.Dispose() }
    Test-Bundle $bundle $version
    Write-Status "Verified $version from $repo"
    if ($CheckOnly) { return }
    Add-AppxPackage -Path $bundle -DeferRegistrationWhenPackagesAreInUse -ErrorAction Stop
    $now = (Get-AppxPackage -Name BrunoFaria.NanaZip).Version
    if ([version]$now -ge [version]$version) { Write-Status "Installed $now" }
    else { Write-Status "Registration of $version deferred until NanaZip closes" }
} catch {
    Write-Status "Failed: $($_.Exception.Message)"
    throw
} finally {
    if ($temp -and (Test-Path -LiteralPath $temp)) {
        if ((Split-Path (Resolve-Path -LiteralPath $temp).Path -Parent) -eq $base) {
            Remove-Item -LiteralPath $temp -Recurse -Force
        }
    }
}

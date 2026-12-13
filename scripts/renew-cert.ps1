param([switch]$Force)

$ErrorActionPreference = "Stop"

Set-Location "F:\RGR_OS\wordpress-honcharuk-windows"

$openssl = "F:\Git\ucrt64\bin\openssl.exe"
$cert = "nginx-conf/certs/dasha-honcharuk.crt"
$key = "nginx-conf/certs/dasha-honcharuk.key"
$config = "scripts/openssl.cnf"
$log = "scripts/renew-cert.log"

function Write-Log($message) {
    $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $message"
    Write-Host $line
    Add-Content -Path $log -Value $line
}

Write-Log "Certificate check started"

if (-not $Force) {
    & $openssl x509 -checkend 2592000 -noout -in $cert

    if ($LASTEXITCODE -eq 0) {
        Write-Log "Certificate is valid. Renewal is not required."
        exit 0
    }
}

docker compose exec -T webserver-honcharuk nginx -t
if ($LASTEXITCODE -ne 0) {
    Write-Log "ERROR: Nginx is not ready"
    exit 1
}

Write-Log "Renewing SSL certificate"

& $openssl req -new -x509 `
    -key $key `
    -out "$cert.new.crt" `
    -days 365 `
    -config $config `
    -subj "/C=UA/ST=Lviv/L=Lviv/O=LPNU/OU=CAD/CN=dasha-honcharuk.local" `
    -addext "subjectAltName=DNS:dasha-honcharuk.local,DNS:www.dasha-honcharuk.local"

if ($LASTEXITCODE -ne 0) {
    Write-Log "ERROR: Certificate generation failed"
    exit 1
}

Copy-Item $cert "$cert.backup.crt" -Force

try {
    Move-Item "$cert.new.crt" $cert -Force

    docker compose exec -T webserver-honcharuk nginx -t
    if ($LASTEXITCODE -ne 0) {
        throw "Nginx configuration test failed"
    }

    docker compose exec -T webserver-honcharuk nginx -s reload
    if ($LASTEXITCODE -ne 0) {
        throw "Nginx reload failed"
    }

    Write-Log "SSL certificate successfully renewed"
    & $openssl x509 -in $cert -noout -dates -serial
}
catch {
    Copy-Item "$cert.backup.crt" $cert -Force
    docker compose exec -T webserver-honcharuk nginx -s reload
    Write-Log "ERROR: Previous certificate restored"
    exit 1
}

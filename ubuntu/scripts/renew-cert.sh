#!/bin/bash
set -e

cd /home/vboxuser/wordpress-honcharuk

CERT="nginx-conf/certs/dasha-honcharuk.crt"
KEY="nginx-conf/certs/dasha-honcharuk.key"

echo "Certificate check: $(date)"

if [ "${1:-}" != "--force" ] && \
   openssl x509 -checkend 2592000 -noout -in "$CERT"
then
    echo "Certificate is valid. Renewal is not required."
    exit 0
fi

echo "Renewing SSL certificate..."

runuser -u vboxuser -- openssl req -new -x509 \
    -key "$KEY" \
    -out "${CERT}.new" \
    -days 365 \
    -subj "/C=UA/ST=Lviv/L=Lviv/O=LPNU/OU=CAD/CN=dasha-honcharuk.local" \
    -addext "subjectAltName=DNS:dasha-honcharuk.local,DNS:www.dasha-honcharuk.local"

runuser -u vboxuser -- mv "${CERT}.new" "$CERT"

docker exec webserver-honcharuk nginx -t
docker exec webserver-honcharuk nginx -s reload

echo "SSL certificate successfully renewed."
openssl x509 -in "$CERT" -noout -dates -serial

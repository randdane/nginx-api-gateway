#!/bin/bash
set -e

# Directory for certificates
mkdir -p certs
cd certs

echo "Generating Root CA..."
# 1. Create the Root CA
openssl req -x509 -sha256 -nodes -days 365 -newkey rsa:2048 \
  -keyout ca.key -out ca.crt \
  -subj "/CN=MyInternalCA/O=MyCompany"

echo "Generating Server Certificate..."
# 2. Create the Server Key & CSR
openssl req -new -newkey rsa:2048 -nodes \
  -keyout server.key -out server.csr \
  -subj "/CN=gateway.local/O=MyCompany"

# 3. Sign the Server Cert
openssl x509 -req -CA ca.crt -CAkey ca.key -CAcreateserial \
  -in server.csr -out server.crt -days 365 -sha256

echo "Generating Client Certificate (Alice)..."
# 4. Create the Client Key & CSR
openssl req -new -newkey rsa:2048 -nodes \
  -keyout client.key -out client.csr \
  -subj "/CN=Alice/O=Engineering"

# 5. Sign the Client Cert
openssl x509 -req -CA ca.crt -CAkey ca.key -CAcreateserial \
  -in client.csr -out client.crt -days 365 -sha256

# 6. Package Client Cert
openssl pkcs12 -export -out client.p12 -inkey client.key -in client.crt -passout pass:password

echo "Certificates generated in $(pwd)"
cd ..

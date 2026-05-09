#!/bin/bash

# Busca los certs en la carpeta certs/ relativa a este script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERTS_DIR="$SCRIPT_DIR/certs"

CA_CERT="$CERTS_DIR/ca.crt"
SERVER_CERT="$CERTS_DIR/server.crt"
HOST="localhost"
PORT=1235

echo ""

echo "  1. Verificacion del certificado"
openssl verify -CAfile "$CA_CERT" "$SERVER_CERT"
echo ""

echo "  2. Detalles del certificado raiz (CA)"
echo ""
openssl x509 -in "$CA_CERT" -noout \
  -subject \
  -issuer \
  -dates \
  -serial \
  -fingerprint \
  -ext basicConstraints,keyUsage
echo ""

echo "  3. Detalles del certificado"
echo ""
openssl x509 -in "$SERVER_CERT" -noout \
  -subject \
  -issuer \
  -dates \
  -serial \
  -fingerprint \
  -ext basicConstraints,subjectAltName,keyUsage,extendedKeyUsage
echo ""

echo "  4. TLS - Conexion $HOST:$PORT"

echo Q | openssl s_client \
  -connect "$HOST:$PORT" \
  -CAfile "$CA_CERT" \
  -brief 2>/dev/null || \
echo Q | openssl s_client \
  -connect "$HOST:$PORT" \
  -CAfile "$CA_CERT" 2>&1 | grep -E \
  "Server certificate|subject|issuer|SSL handshake|Protocol|Cipher|Verify return"
echo ""

echo "  5. Protocolos"
echo ""
echo Q | openssl s_client \
  -connect "$HOST:$PORT" \
  -CAfile "$CA_CERT" 2>&1 | grep -E \
  "Protocol|Cipher|Session-ID|TLS|Master-Key|Verify"
echo ""

echo "  6. llave publica del servidor"
echo ""
openssl x509 -in "$SERVER_CERT" -noout -text 2>/dev/null | grep -A6 "Public Key Algorithm"
echo ""

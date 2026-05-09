#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERTS_DIR="$SCRIPT_DIR/certs"

CA_CERT="$CERTS_DIR/ca.crt"
CA_NAME="AmeriBank Root CA"


echo " Verificando que el certificado CA exista"
if [ ! -f "$CA_CERT" ]; then
  echo "      Error: no se encuentra $CA_CERT"
  echo "      Corre generar_pki.py primero."
  exit 1
fi
echo "      Encontrado: $CA_CERT  ($(wc -c < "$CA_CERT") bytes)"

echo ""
echo " Instalando CA en el store del sistema"
cp "$CA_CERT" /usr/local/share/ca-certificates/ameribank-root-ca.crt
echo "      Copiado a: /usr/local/share/ca-certificates/ameribank-root-ca.crt"
update-ca-certificates
echo "      Sistema actualizado."

echo ""
echo " Instalando CA en Firefox."

if ! command -v certutil &>/dev/null; then
  echo "      certutil no encontrado."
  apt-get install -y libnss3-tools > /dev/null 2>&1
  echo "      libnss3-tools instalado."
fi

# Detectar usuario real (quien ejecuto sudo, o el usuario actual)
REAL_USER="${SUDO_USER:-$USER}"
FF_FOUND=0

for PROFILE_DIR in /home/"$REAL_USER"/.mozilla/firefox/*.default* \
                   /home/"$REAL_USER"/.mozilla/firefox/*.esr*; do
  if [ -d "$PROFILE_DIR" ]; then
    echo "      Perfil encontrado: $(basename "$PROFILE_DIR")"
    certutil -A \
      -n "$CA_NAME" \
      -t "CT,," \
      -i "$CA_CERT" \
      -d "sql:$PROFILE_DIR"
    echo "      CA importada al perfil con trust para TLS"
    FF_FOUND=1
  fi
done

if [ "$FF_FOUND" -eq 0 ]; then
  echo "      No se encontraron perfiles de Firefox."
fi

echo ""
echo " Verificando cadena de confianza con openssl..."
VERIFY=$(openssl verify -CAfile "$CA_CERT" "$CERTS_DIR/server.crt" 2>&1)
echo "      openssl verify: $VERIFY"

if echo "$VERIFY" | grep -q "OK"; then
  echo "      Cadena CA -> servidor: VALIDA"
else
  echo "      fallo."
fi

echo ""
echo "Listo."
echo ""

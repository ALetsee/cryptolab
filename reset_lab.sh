#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONTAINER_NAME="apache-http-lab"
IMAGE_NAME="apache-https-lab-img"
LAB_DIR="$SCRIPT_DIR/lab_http"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
BOLD='\033[1m'

echo ""
echo -e "  ${YELLOW}Esto eliminara:${NC}"
echo -e "    Contenedor : $CONTAINER_NAME"
echo -e "    Imagen      : $IMAGE_NAME"
echo -e "    Directorio  : $LAB_DIR"
echo ""
echo -e "  ${YELLOW}NO toca:${NC} certs/, scripts, generar_pki.py"
echo ""
printf "  Confirmar? (s/n): "
read -r confirm
echo ""

if [ "$confirm" != "s" ]; then
  echo -e "  Cancelado.\n"
  exit 0
fi

echo "  [1/3] Eliminando contenedor"
if docker inspect "$CONTAINER_NAME" &>/dev/null; then
  docker rm -f "$CONTAINER_NAME" > /dev/null
  echo -e "        ${GREEN}Contenedor eliminado.${NC}"
else
  echo -e "        ${YELLOW}No existia.${NC}"
fi

echo "  [2/3] Eliminando imagen"
if docker image inspect "$IMAGE_NAME" &>/dev/null; then
  docker rmi -f "$IMAGE_NAME" > /dev/null
  echo -e "        ${GREEN}Imagen eliminada.${NC}"
else
  echo -e "        ${YELLOW}No existia.${NC}"
fi

if [ -d "$LAB_DIR" ]; then
  rm -rf "$LAB_DIR"
  echo -e "        ${GREEN}Directorio eliminado.${NC}"
else
  echo -e "        ${YELLOW}No existia.${NC}"
fi

echo "  [3/3] Eliminando CA del sistema y Firefox"
rm -f /usr/local/share/ca-certificates/ameribank-root-ca.crt
update-ca-certificates > /dev/null 2>&1
echo -e "        ${GREEN}CA eliminada del store del sistema.${NC}"

REAL_USER="${SUDO_USER:-$USER}"
for PROFILE_DIR in /home/"$REAL_USER"/.mozilla/firefox/*.default* \
                   /home/"$REAL_USER"/.mozilla/firefox/*.esr*; do
  if [ -d "$PROFILE_DIR" ]; then
    certutil -D -n "AmeriBank Root CA" -d "sql:$PROFILE_DIR" 2>/dev/null
    echo -e "        ${GREEN}CA eliminada del perfil Firefox: $(basename "$PROFILE_DIR")${NC}"
  fi
done

echo -e "\n  ${GREEN}${BOLD}Reset completo.${NC}\n"

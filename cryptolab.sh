#!/bin/bash

CONTAINER_NAME="apache-http-lab"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Si no tenemos acceso al socket de docker, reejecutar con newgrp docker
if ! docker info &>/dev/null 2>&1; then
  if groups "$USER" | grep -q docker; then
    exec newgrp docker "$0" "$@"
  else
    echo -e "\n  ${RED}[!]${NC} Tu usuario no esta en el grupo docker."
    echo -e "      Corre: sudo usermod -aG docker \$USER  y luego cierra sesion.\n"
    exit 1
  fi
fi

get_status() {
  docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null
}

get_ports() {
  docker inspect -f '{{range $p, $conf := .NetworkSettings.Ports}}{{$p}}->{{(index $conf 0).HostPort}} {{end}}' "$CONTAINER_NAME" 2>/dev/null
}

detect_modo() {
  local ports
  ports=$(get_ports)
  if echo "$ports" | grep -q "443/tcp"; then
    echo "HTTPS"
  else
    echo "HTTP"
  fi
}

get_http_port() {
  docker inspect -f '{{range $p, $conf := .NetworkSettings.Ports}}{{if eq $p "80/tcp"}}{{(index $conf 0).HostPort}}{{end}}{{end}}' "$CONTAINER_NAME" 2>/dev/null
}

get_https_port() {
  docker inspect -f '{{range $p, $conf := .NetworkSettings.Ports}}{{if eq $p "443/tcp"}}{{(index $conf 0).HostPort}}{{end}}{{end}}' "$CONTAINER_NAME" 2>/dev/null
}

show_status() {
  echo ""
  echo "         cryptolab"
  echo ""

  local state
  state=$(get_status)

  if [ "$state" = "true" ]; then
    local modo http_port https_port
    modo=$(detect_modo)
    http_port=$(get_http_port)
    https_port=$(get_https_port)

    echo -e "  Estado:     ${GREEN}${BOLD}CORRIENDO${NC}"
    echo -e "  Contenedor: $CONTAINER_NAME"
    echo -e "  Modo:       $modo"

    if [ "$modo" = "HTTPS" ]; then
      echo -e "  HTTP  :     ${CYAN}http://localhost:$http_port${NC}  (redirige a HTTPS)"
      echo -e "  HTTPS :     ${CYAN}https://localhost:$https_port${NC}"
      echo -e "  Puertos:    $http_port -> 80  |  $https_port -> 443"
    else
      echo -e "  URL:        ${CYAN}http://localhost:$http_port${NC}"
      echo -e "  Puerto:     $http_port -> 80"
    fi

  elif docker inspect "$CONTAINER_NAME" &>/dev/null; then
    echo -e "  Estado:     ${YELLOW}${BOLD}DETENIDO${NC}"
    echo -e "  Contenedor: $CONTAINER_NAME"
  else
    echo -e "  Estado:     ${RED}${BOLD}NO EXISTE${NC}"
  fi
  echo ""
}

do_start() {
  local state
  state=$(get_status)

  if [ "$state" = "true" ]; then
    echo -e "\n  ${YELLOW}Ya esta corriendo.${NC}\n"
    show_status
    return
  fi

  if ! docker inspect "$CONTAINER_NAME" &>/dev/null; then
    exit 1
  fi

  echo -e "\n  [*] Encendiendo lab"
  docker start "$CONTAINER_NAME" > /dev/null
  sleep 2

  if [ "$(get_status)" = "true" ]; then
    echo -e "  ${GREEN}${BOLD}[OK]${NC} Lab encendido.\n"
    show_status
  else
    echo -e "  ${RED}[!]${NC} Error. Revisa: docker logs $CONTAINER_NAME\n"
    exit 1
  fi
}

do_stop() {
  local state
  state=$(get_status)

  if [ "$state" != "true" ]; then
    echo -e "\n  ${YELLOW}El lab ya esta detenido.${NC}\n"
    return
  fi

  echo -e "\n  [*] Apagando lab..."
  docker stop "$CONTAINER_NAME" > /dev/null
  echo -e "  ${GREEN}${BOLD}[OK]${NC} Lab apagado.\n"
}

show_menu() {
  echo ""
  echo ""
  echo -e "  ${BOLD}1.${NC} Encender"
  echo -e "  ${BOLD}2.${NC} Apagar"
  echo -e "  ${BOLD}3.${NC} Status"
  echo ""
  printf "  Opcion: "
  read -r opt
  echo ""

  case "$opt" in
    1) do_start ;;
    2) do_stop ;;
    3) show_status ;;
    *) echo -e "  ${RED}Opcion invalida.${NC}\n" ;;
  esac
}

show_menu

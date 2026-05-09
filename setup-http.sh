#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REAL_USER="${SUDO_USER:-$USER}"

CONTAINER_NAME="apache-http-lab"
PORT=1234
WEB_DIR="$SCRIPT_DIR/lab_http/html"
APACHE_CONF="$SCRIPT_DIR/lab_http/apache.conf"


if ! command -v docker &>/dev/null; then
  echo "Instalando Docker"
  curl -fsSL https://get.docker.com | sh
  systemctl enable docker
  systemctl start docker
  usermod -aG docker "$REAL_USER"
  echo "Docker instalado."
else
  echo "Docker ya instalado."
fi

echo ""
docker rm -f "$CONTAINER_NAME" 2>/dev/null && echo " Contenedor anterior eliminado." || echo "[*] Sin contenedor previo."

mkdir -p "$WEB_DIR"

if [ -d "$APACHE_CONF" ]; then
  rm -rf "$APACHE_CONF"
fi

cat > "$WEB_DIR/index.html" << 'HTML'
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Cryptography</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      background: #0a0f1e;
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .bg-grid {
      position: fixed;
      inset: 0;
      background-image:
        linear-gradient(rgba(30,90,200,0.07) 1px, transparent 1px),
        linear-gradient(90deg, rgba(30,90,200,0.07) 1px, transparent 1px);
      background-size: 40px 40px;
      z-index: 0;
    }
    .warning-banner {
      position: fixed;
      top: 0; left: 0; right: 0;
      background: #b91c1c;
      color: white;
      text-align: center;
      padding: 8px;
      font-size: 13px;
      font-weight: 600;
      z-index: 100;
    }
    .warning-banner span {
      background: #fef08a;
      color: #7c2d12;
      padding: 1px 8px;
      border-radius: 4px;
      margin-right: 6px;
      font-size: 11px;
    }
    .container {
      position: relative;
      z-index: 1;
      width: 100%;
      max-width: 420px;
      padding: 20px;
    }
    .logo-area { text-align: center; margin-bottom: 32px; }
    .bank-icon {
      width: 64px;
      height: 64px;
      background: linear-gradient(135deg, #1e3a8a, #2563eb);
      border-radius: 16px;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      margin-bottom: 14px;
      box-shadow: 0 0 30px rgba(37,99,235,0.4);
    }
    .bank-icon svg { width: 34px; height: 34px; fill: white; }
    .logo-area h1 { color: #e2e8f0; font-size: 26px; font-weight: 700; letter-spacing: -0.5px; }
    .logo-area p { color: #64748b; font-size: 13px; margin-top: 4px; }
    .card {
      background: rgba(15, 23, 42, 0.9);
      border: 1px solid rgba(51, 65, 85, 0.8);
      border-radius: 16px;
      padding: 36px;
      box-shadow: 0 25px 50px rgba(0,0,0,0.5);
    }
    .card h2 { color: #cbd5e1; font-size: 18px; font-weight: 600; margin-bottom: 6px; }
    .card .subtitle { color: #475569; font-size: 13px; margin-bottom: 28px; }
    .field { margin-bottom: 18px; }
    .field label {
      display: block;
      color: #94a3b8;
      font-size: 12px;
      font-weight: 600;
      letter-spacing: 0.8px;
      text-transform: uppercase;
      margin-bottom: 8px;
    }
    .field input {
      width: 100%;
      background: rgba(30, 41, 59, 0.8);
      border: 1px solid rgba(71, 85, 105, 0.6);
      border-radius: 8px;
      padding: 12px 14px;
      color: #e2e8f0;
      font-size: 15px;
      outline: none;
      transition: border-color 0.2s, box-shadow 0.2s;
    }
    .field input:focus {
      border-color: #2563eb;
      box-shadow: 0 0 0 3px rgba(37,99,235,0.2);
    }
    .field input::placeholder { color: #334155; }
    .btn-login {
      width: 100%;
      background: linear-gradient(135deg, #1d4ed8, #2563eb);
      color: white;
      border: none;
      border-radius: 8px;
      padding: 13px;
      font-size: 15px;
      font-weight: 600;
      cursor: pointer;
      margin-top: 8px;
      transition: opacity 0.2s, transform 0.1s;
    }
    .btn-login:hover { opacity: 0.9; transform: translateY(-1px); }
    .btn-login:active { transform: translateY(0); }
    .footer { text-align: center; margin-top: 24px; color: #334155; font-size: 11px; }
  </style>
</head>
<body>
  <div class="bg-grid"></div>
    Conexion HTTP
  </div>
  <div class="container">
    <div class="logo-area">
      <div class="bank-icon">
        <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
          <path d="M12 2L2 7v1h20V7L12 2zM4 10v7H2v2h20v-2h-2v-7h-2v7h-3v-7h-2v7H9v-7H7v7H4v-7H4z"/>
        </svg>
      </div>
      <h1>Alestra</h1>
      <p>Portal Alestra</p>
    </div>
    <div class="card">
      <h2>Iniciar Sesion</h2>
      <p class="subtitle">Ingresa tus credenciales para acceder</p>
      <form method="POST" action="#">
        <div class="field">
          <label>Usuario</label>
          <input type="text" name="username" placeholder="usuario@amerikkkk.com" autocomplete="off">
        </div>
        <div class="field">
          <label>Contrasena</label>
          <input type="password" name="password" placeholder="••••••••••">
        </div>
        <button type="submit" class="btn-login">Ingresar al Portal</button>
      </form>
    </div>
  </div>
</body>
</html>
HTML

cat > "$APACHE_CONF" << 'CONF'
ServerName localhost

<VirtualHost *:80>
    DocumentRoot /var/www/html
    DirectoryIndex index.html

    <Directory /var/www/html>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
CONF

echo "Levantando contenedor"
echo ""

docker run -d \
  --name "$CONTAINER_NAME" \
  -p "$PORT:80" \
  -v "$WEB_DIR:/var/www/html" \
  -v "$APACHE_CONF:/etc/apache2/sites-enabled/000-default.conf" \
  php:8.2-apache

sleep 3

STATUS=$(docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null)

if [ "$STATUS" = "true" ]; then
  echo "  Listo wei"
  echo ""
  echo "  URL:        http://localhost:$PORT"
  echo "  Contenedor: $CONTAINER_NAME"
  echo "  Modo:       HTTP sin cifrado"
  echo "  Puerto:     $PORT"
  echo ""
else
  echo "Error"
fi

#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERTS_DIR="$SCRIPT_DIR/certs"
HTML_DIR="$SCRIPT_DIR/lab_http/html"

CONTAINER_NAME="apache-http-lab"
PORT_HTTP=1234
PORT_HTTPS=1235



echo " Verificando que el contenedor esta corriendo"
STATUS=$(docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null || echo "false")
if [ "$STATUS" != "true" ]; then
  echo "      Error: el contenedor $CONTAINER_NAME no esta corriendo."
  exit 1
fi
echo "      Contenedor: $CONTAINER_NAME"
echo "      Estado: corriendo"

echo ""
echo " Verificando que los certificados existen"
for archivo in ca.crt server.crt server.key; do
  if [ ! -f "$CERTS_DIR/$archivo" ]; then
    echo "      Error: no se encuentra $CERTS_DIR/$archivo"
    exit 1
  fi
  echo "      Encontrado: $archivo  ($(wc -c < "$CERTS_DIR/$archivo") bytes)"
done

echo ""
echo " Recreando contenedor sin bind mount de apache.conf"
docker stop "$CONTAINER_NAME" > /dev/null
echo "      Contenedor detenido."
docker rm "$CONTAINER_NAME" > /dev/null
echo "      Contenedor eliminado."

docker run -d \
  --name "$CONTAINER_NAME" \
  -p "$PORT_HTTP:80" \
  -p "$PORT_HTTPS:443" \
  -v "$HTML_DIR:/var/www/html" \
  php:8.2-apache > /dev/null

echo "      Puertos mapeados: $PORT_HTTP->80  $PORT_HTTPS->443"

sleep 2

echo ""
echo "Generando index.html en $HTML_DIR"
mkdir -p "$HTML_DIR"

cat > "$HTML_DIR/index.html" << 'HTML'
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Deloitte</title>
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
    .secure-banner {
      position: fixed;
      top: 0; left: 0; right: 0;
      background: #15803d;
      color: white;
      text-align: center;
      padding: 8px;
      font-size: 13px;
      font-weight: 600;
      z-index: 100;
    }
    .secure-banner span {
      background: #bbf7d0;
      color: #14532d;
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
      background: linear-gradient(135deg, #14532d, #15803d);
      border-radius: 16px;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      margin-bottom: 14px;
      box-shadow: 0 0 30px rgba(21,128,61,0.4);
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
      border-color: #15803d;
      box-shadow: 0 0 0 3px rgba(21,128,61,0.2);
    }
    .field input::placeholder { color: #334155; }
    .btn-login {
      width: 100%;
      background: linear-gradient(135deg, #14532d, #15803d);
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
    Conexion cifrada con tls we
  </div>
  <div class="container">
    <div class="logo-area">
      <div class="bank-icon">
        <svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
          <path d="M12 2L2 7v1h20V7L12 2zM4 10v7H2v2h20v-2h-2v-7h-2v7h-3v-7h-2v7H9v-7H7v7H4v-7H4z"/>
        </svg>
      </div>
      <h1>Deloitte</h1>
      <p>Portal Deloitte</p>
    </div>
    <div class="card">
      <h2>Iniciar Sesion</h2>
      <p class="subtitle">Ingresa tus credenciales para acceder</p>
      <form method="POST" action="#">
        <div class="field">
          <label>Usuario</label>
          <input type="text" name="username" placeholder="usuario@diloit.com" autocomplete="off">
        </div>
        <div class="field">
          <label>Contrasena</label>
          <input type="password" name="password" placeholder="••••••••••">
        </div>
        <button type="submit" class="btn-login">Ingresar</button>
      </form>
    </div>
  </div>
</body>
</html>
HTML

echo "      Escrito: $HTML_DIR/index.html  ($(wc -c < "$HTML_DIR/index.html") bytes)"

echo ""
echo " Copiando certificados al contenedor en /etc/ssl/certs/lab/"
docker exec -w /tmp "$CONTAINER_NAME" mkdir -p /etc/ssl/certs/lab
docker cp "$CERTS_DIR/ca.crt"     "$CONTAINER_NAME":/etc/ssl/certs/lab/ca.crt
docker cp "$CERTS_DIR/server.crt" "$CONTAINER_NAME":/etc/ssl/certs/lab/server.crt
docker cp "$CERTS_DIR/server.key" "$CONTAINER_NAME":/etc/ssl/certs/lab/server.key
echo "      ca.crt     -> /etc/ssl/certs/lab/ca.crt"
echo "      server.crt -> /etc/ssl/certs/lab/server.crt"
echo "      server.key -> /etc/ssl/certs/lab/server.key"

echo ""
echo "[ Aplicando permisos al server.key"
docker exec -w /tmp "$CONTAINER_NAME" chmod 600 /etc/ssl/certs/lab/server.key
docker exec -w /tmp "$CONTAINER_NAME" chown root:root /etc/ssl/certs/lab/server.key
echo "      Permisos: 600 (solo root puede leer la llave privada)"

echo ""
echo "Habilitando modulos SSL, headers y rewrite"
docker exec -w /tmp "$CONTAINER_NAME" a2enmod ssl     2>/dev/null | grep -v "^$" || true
docker exec -w /tmp "$CONTAINER_NAME" a2enmod headers 2>/dev/null | grep -v "^$" || true
docker exec -w /tmp "$CONTAINER_NAME" a2enmod rewrite 2>/dev/null | grep -v "^$" || true
echo "      mod_ssl     : habilitado  (maneja TLS/SSL)"
echo "      mod_headers : habilitado  (permite agregar headers de seguridad)"
echo "      mod_rewrite : habilitado  (permite redireccion HTTP -> HTTPS)"

echo ""
echo "Escribiendo configuracion de VirtualHost HTTP y HTTPS"

cat > /tmp/lab-apache.conf << 'APACHECONF'
ServerName localhost

<VirtualHost *:80>
    DocumentRoot /var/www/html

    RewriteEngine On
    RewriteRule ^(.*)$ https://localhost:1235$1 [R=301,L]
</VirtualHost>

<VirtualHost *:443>
    DocumentRoot /var/www/html
    DirectoryIndex index.html

    SSLEngine on
    SSLCertificateFile      /etc/ssl/certs/lab/server.crt
    SSLCertificateKeyFile   /etc/ssl/certs/lab/server.key
    SSLCACertificateFile    /etc/ssl/certs/lab/ca.crt

    SSLProtocol             -all +TLSv1.2 +TLSv1.3
    SSLCipherSuite          HIGH:!aNULL:!MD5
    SSLHonorCipherOrder     on

    Header always set Strict-Transport-Security "max-age=63072000"

    <Directory /var/www/html>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
APACHECONF

docker cp /tmp/lab-apache.conf "$CONTAINER_NAME":/etc/apache2/sites-enabled/000-default.conf
rm /tmp/lab-apache.conf

echo "      VirtualHost *:80  -> redirige todo a https://localhost:$PORT_HTTPS (301)"
echo "      VirtualHost *:443 -> sirve HTTPS con los certificados generados"
echo ""
echo "      SSLCertificateFile    : /etc/ssl/certs/lab/server.crt"
echo "      SSLCertificateKeyFile : /etc/ssl/certs/lab/server.key"
echo "      SSLCACertificateFile  : /etc/ssl/certs/lab/ca.crt"
echo "      SSLProtocol           : TLSv1.2 y TLSv1.3 unicamente"
echo "      SSLCipherSuite        : HIGH:!aNULL:!MD5"

echo ""
echo " Habilitando puerto 443 y reiniciando Apache"
docker exec -w /tmp "$CONTAINER_NAME" bash -c "grep -q 'Listen 443' /etc/apache2/ports.conf || echo 'Listen 443' >> /etc/apache2/ports.conf"
echo "      Puerto 443 registrado en ports.conf"
docker exec -w /tmp "$CONTAINER_NAME" apache2ctl graceful
echo "      Apache reiniciado con la nueva configuracion"

sleep 2

STATUS=$(docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME" 2>/dev/null || echo "false")
if [ "$STATUS" = "true" ]; then
  echo ""
  echo "HTTPS activo."
  echo ""
  echo "  HTTP  : http://localhost:$PORT_HTTP (Redirecciona)"
  echo "  HTTPS : https://localhost:$PORT_HTTPS"
  echo "  Modo  : TLS 1.2 / TLS 1.3"
  echo ""
else
  echo ""
  echo "  Error al iniciar."
  exit 1
fi

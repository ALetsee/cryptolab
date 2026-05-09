# CryptoLab — TLS 1.3 

Lab de criptografía con Apache + Docker que demuestra la diferencia entre HTTP plano y HTTPS con certificados propios generados con RSA + X.509.

---

## Requisitos

```bash
sudo apt update
sudo apt install python3-cryptography python3
```

---

## Instalación

### 1. Clonar el repositorio

```bash
git clone https://github.com/ALetsee/cryptolab.git
cd cryptolab
```

### 2. Dar permisos de ejecución a todos los scripts

```bash
sudo chmod +x *
```

---

## Orden de ejecución

> Todos los comandos se corren con `sudo`.

### Paso 1 — Levantar servidor HTTP

```bash
sudo ./setup-http.sh
```

Instala Docker si no está, levanta el contenedor Apache en HTTP (puerto 1234) y crea el directorio `lab_http/`.

---

### Paso 2 — Generar PKI (llaves y certificados)

```bash
sudo python3 generar_pki.py
```

Genera las llaves RSA 2048-bit y los certificados X.509. Crea la carpeta `certs/` con:

- `ca.key` — llave privada de la CA (no compartir)
- `ca.crt` — certificado raíz de la CA
- `server.key` — llave privada del servidor
- `server.crt` — certificado del servidor firmado por la CA

---

### Paso 3 — Configurar HTTPS

```bash
sudo ./setup_https.sh
```

Recrea el contenedor con el puerto 443 habilitado, copia los certificados adentro y configura Apache con TLS 1.2/1.3. El puerto 1234 queda como redirección automática a HTTPS (puerto 1235).

---

### Paso 4 — Instalar la CA en el sistema y Firefox

```bash
sudo ./instalar_ca.sh
```

Registra la CA raíz en el store del sistema y en los perfiles de Firefox para que el navegador confíe en los certificados generados.

> **Después de esto cierra Firefox completamente y vuelve a abrirlo.** Los certificados no se aplican hasta reiniciar el navegador.

---

## Scripts adicionales

| Script | Descripción |
|---|---|
| `cryptolab.sh` | Menú para encender, apagar o ver el status del contenedor |
| `analizar_cert.sh` | Verifica la cadena de confianza, detalles del cert y conexión TLS |
| `reset_lab.sh` | Borra el contenedor, imagen, directorio y CA del sistema para empezar de cero |

```bash
sudo ./cryptolab.sh
sudo ./analizar_cert.sh
sudo ./reset_lab.sh
```

---

## Estructura del proyecto

```
cryptolab/
├── certs/                  # generado por generar_pki.py
│   ├── ca.key
│   ├── ca.crt
│   ├── server.key
│   └── server.crt
├── lab_http/               # generado por setup-http.sh
│   └── html/
│       └── index.html
├── generar_pki.py
├── setup-http.sh
├── setup_https.sh
├── instalar_ca.sh
├── cryptolab.sh
├── analizar_cert.sh
└── reset_lab.sh
```
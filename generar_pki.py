#!/usr/bin/env python3

from cryptography import x509
from cryptography.x509.oid import NameOID
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.hazmat.backends import default_backend
from datetime import datetime, timezone, timedelta
import os

# Directorio de salida: misma carpeta donde esta este script
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_DIR = os.path.join(SCRIPT_DIR, "certs")
os.makedirs(OUTPUT_DIR, exist_ok=True)


# Funciones
def pedir_datos(titulo, campos):
    print(f"\n{titulo}")
    datos = {}
    for clave, label, ejemplo in campos:
        val = input(f"  {label} (ej: {ejemplo}): ").strip()
        datos[clave] = val if val else ejemplo
    return datos


def generar_llave_rsa(rol):
    print(f"\n  1/3 Generando par de llaves RSA para {rol}")
    print(f"        Algoritmo : RSA")
    print(f"        Exponente : 65537 (e estandar Fermat F4)")
    print(f"        Tamano    : 2048 bits")

    llave = rsa.generate_private_key(
        public_exponent=65537,
        key_size=2048,
        backend=default_backend() # Genera todo, rsa operaciones etc
    )

    pub  = llave.public_key().public_numbers()
    priv = llave.private_numbers()

    print(f"        Llave generada.")
    print(f"        Modulo n  : {str(pub.n)[:60]}") # n = p * q
    print(f"        Exp pub e : {pub.e}") # E = Exponente para cifrar 
    print(f"        Exp priv d: {str(priv.d)[:60]}") # Privado para cifrar o decifrar
    print(f"        Primo p   : {str(priv.p)[:40]}")
    print(f"        Primo q   : {str(priv.q)[:40]}")

    return llave


def guardar_llave(llave, path, rol):
    print(f"\n  2/3 Serializando llave privada de {rol} a PEM") 
    print(f"        Formato   : TraditionalOpenSSL (PKCS#1)")
    print(f"        Cifrado   : Ninguno (NoEncryption)")

    pem = llave.private_bytes( 
        encoding=serialization.Encoding.PEM, # -> Base 64 cabeceras
        format=serialization.PrivateFormat.TraditionalOpenSSL, # OpenSSL del contenido 
        encryption_algorithm=serialization.NoEncryption() # sin password
    )

    with open(path, "wb") as f:
        f.write(pem)

    print(f"        Guardado  : {path}")
    print(f"        Tamano    : {len(pem)} bytes")


def guardar_cert(cert, path, rol):
    print(f"\n  3/3 Serializando certificado de {rol} a PEM")

    pem = cert.public_bytes(serialization.Encoding.PEM) # convierte el cert -> bytes

    with open(path, "wb") as f: # Abre el archivo y pone el contenido en binario "wb/ write binary"
        f.write(pem) # escribe los bytes
        
    print(f"        Guardado  : {path}")
    print(f"        Tamano    : {len(pem)} bytes")


def crear_ca():
    datos = pedir_datos(
        "Datos para la CA Raiz (Autoridad Certificadora):",
        [
            ("C",  "C  (pais, 2 letras)",  "MX"),
            ("ST", "ST (estado/provincia)", "Mexico City"),
            ("L",  "L  (ciudad)",           "Mexico City"),
            ("O",  "O  (organizacion)",     "Deloitte"),
            ("CN", "CN (nombre comun)",     "Deloitte CA"),
        ]
    )

    llave_ca = generar_llave_rsa("CA Raiz")

    print(f"\n  Construyendo identidad de la CA")
    subject = x509.Name([
        x509.NameAttribute(NameOID.COUNTRY_NAME,           datos["C"]),
        x509.NameAttribute(NameOID.STATE_OR_PROVINCE_NAME, datos["ST"]),
        x509.NameAttribute(NameOID.LOCALITY_NAME,          datos["L"]),
        x509.NameAttribute(NameOID.ORGANIZATION_NAME,      datos["O"]),
        x509.NameAttribute(NameOID.COMMON_NAME,            datos["CN"]),
    ])
    print(f"        C  = {datos['C']}")
    print(f"        ST = {datos['ST']}")
    print(f"        L  = {datos['L']}")
    print(f"        O  = {datos['O']}")
    print(f"        CN = {datos['CN']}")
    print(f"        Subject == Issuer (self-signed)")

    ahora  = datetime.now(timezone.utc)
    expira = ahora + timedelta(days=3650)

    print(f"\n  Validez del certificado CA:")
    print(f"        Desde : {ahora.strftime('%Y-%m-%d %H:%M:%S')} UTC")
    print(f"        Hasta : {expira.strftime('%Y-%m-%d %H:%M:%S')} UTC")

    print(f"\n  Agregando extensiones")
    print(f"        BasicConstraints  : CA=True, pathLen=None (Firma otros tamb)")
    print(f"        SubjectKeyId      : hash SHA-1 de la llave publica")
    print(f"        KeyUsage          : digitalSignature, keyCertSign, cRLSign")

    print(f"\n  Firmando certificado CA con su propia llave privada")

    cert_ca = (
        x509.CertificateBuilder() # incia la creacion del cert
        .subject_name(subject) #  identidad de la CA
        .issuer_name(subject) # quien lo emitio pero es raiz asi que fue ella misma 
        .public_key(llave_ca.public_key())
        .serial_number(x509.random_serial_number()) # numero unico para certificados 
        .not_valid_before(ahora)
        .not_valid_after(expira)
        .add_extension(x509.BasicConstraints(ca=True, path_length=None), critical=True) # Es un CA asi que puede firmar otros certs
        .add_extension(x509.SubjectKeyIdentifier.from_public_key(llave_ca.public_key()), critical=False) # crea un id para el cert publico
        .add_extension(
            x509.KeyUsage(
                digital_signature=True, # puede hacer firmas
                key_cert_sign=True, # puede firmar certs
                crl_sign=True, # puede firmar certs revocados o que va a expirar
                content_commitment=False, # no firma legal o repudio
                key_encipherment=False, # no cifra claves
                data_encipherment=False, # no cifra datos
                key_agreement=False,# no intercambio de llaves
                encipher_only=False, # decifrar
                decipher_only=False # cifrar 
            ),
            critical=True # identifica si es certificado y no lo ignora 
        )
        .sign(llave_ca, hashes.SHA256(), default_backend()) # crea la firma digital RSA y sha256
    )

    print(f"        Firma aplicada con RSA + SHA-256.")
    print(f"        Numero de serie : {cert_ca.serial_number}")
    print(f"        Algoritmo firma : {cert_ca.signature_hash_algorithm.name.upper()}")

    guardar_llave(llave_ca, f"{OUTPUT_DIR}/ca.key", "CA Raiz")
    guardar_cert(cert_ca,   f"{OUTPUT_DIR}/ca.crt", "CA Raiz")

    return llave_ca, cert_ca


def crear_cert_servidor(llave_ca, cert_ca):
    print("\n# Certificado del Servidor")

    datos = pedir_datos(
        "Datos para el certificado del servidor:",
        [
            ("C",  "C  (pais, 2 letras)",  "US"),
            ("ST", "ST (estado/provincia)", "Texas"),
            ("L",  "L  (ciudad)",           "Los Angeles"),
            ("O",  "O  (organizacion)",     "Deloitte LA"),
            ("CN", "CN (dominio/hostname)", "localhost"),
        ]
    )

    llave_srv = generar_llave_rsa("Servidor")

    print(f"\n  Creando identidad del servidor")
    subject = x509.Name([
        x509.NameAttribute(NameOID.COUNTRY_NAME,           datos["C"]),
        x509.NameAttribute(NameOID.STATE_OR_PROVINCE_NAME, datos["ST"]),
        x509.NameAttribute(NameOID.LOCALITY_NAME,          datos["L"]),
        x509.NameAttribute(NameOID.ORGANIZATION_NAME,      datos["O"]),
        x509.NameAttribute(NameOID.COMMON_NAME,            datos["CN"]),
    ])
    print(f"        C  = {datos['C']}")
    print(f"        ST = {datos['ST']}")
    print(f"        L  = {datos['L']}")
    print(f"        O  = {datos['O']}")
    print(f"        CN = {datos['CN']}")
    print(f"        Issuer = {cert_ca.subject.get_attributes_for_oid(NameOID.COMMON_NAME)[0].value}  (firmado por la CA, no self-signed)")

    ahora  = datetime.now(timezone.utc)
    expira = ahora + timedelta(days=365)

    print(f"\n  Validez del certificado servidor:")
    print(f"        Desde : {ahora.strftime('%Y-%m-%d %H:%M:%S')} UTC")
    print(f"        Hasta : {expira.strftime('%Y-%m-%d %H:%M:%S')} UTC")

    print(f"\n  Agregando extensiones")
    print(f"        BasicConstraints  : CA=False  ")
    print(f"        SubjectAltName    : DNS:{datos['CN']}")
    print(f"        KeyUsage          : digitalSignature, keyEncipherment")
    print(f"        ExtendedKeyUsage  : serverAuth")

    print(f"\n  Firmando certificado del servidor con la llave privada de la CA")
    print(f"        La CA avala criptograficamente la identidad de este servidor.")

    cert_srv = (
        x509.CertificateBuilder() # Certificado x509 del server
        .subject_name(subject)
        .issuer_name(cert_ca.subject)
        .public_key(llave_srv.public_key())
        .serial_number(x509.random_serial_number()) # Numero de serie unico del cert
        .not_valid_before(ahora)
        .not_valid_after(expira)
        .add_extension(x509.BasicConstraints(ca=False, path_length=None), critical=True)  # No es CA no puede firmar los otros certifcados
        .add_extension(
            x509.SubjectAlternativeName([
                x509.DNSName(datos["CN"]),
            ]),
            critical=False
                        # SAN es todo y el navegador lo compara con el dominio visitado 
        )
        .add_extension(
            x509.KeyUsage(
                digital_signature=True, # TLS usa esto para hacer firmas digitales
                key_encipherment=True,   # cifrar / intercambiar las llaves tls
                content_commitment=False,# No repudio
                data_encipherment=False, # no cifra
                key_agreement=False,# no intercambio
                key_cert_sign=False, # no firma certs 
                crl_sign=False, # firmar listas CRL
                encipher_only=False,
                decipher_only=False
            ),
            critical=True
        )
        .add_extension(
            x509.ExtendedKeyUsage([x509.ExtendedKeyUsageOID.SERVER_AUTH]), # EKU permisos permitidos, este cert autentica servidores
            critical=False # si no tiene EKU lo ignora 
        )
        .sign(llave_ca, hashes.SHA256(), default_backend())     # La CA firma digitalmente el certificado
    )

    print(f"        Firma aplicada con RSA y SHA-256.")
    print(f"        Numero de serie : {cert_srv.serial_number}")
    print(f"        Algoritmo firma : {cert_srv.signature_hash_algorithm.name.upper()}")

    guardar_llave(llave_srv, f"{OUTPUT_DIR}/server.key", "Servidor")
    guardar_cert(cert_srv,   f"{OUTPUT_DIR}/server.crt", "Servidor")

    return llave_srv, cert_srv


if __name__ == "__main__":

    llave_ca, cert_ca   = crear_ca()
    llave_srv, cert_srv = crear_cert_servidor(llave_ca, cert_ca)

    print(f"\n  Archivos generados en: {OUTPUT_DIR}/")
    print(f"    ca.key     = Llave privada CA      (proteger)")
    print(f"    ca.crt     = Certificado CA raiz")
    print(f"    server.key = Llave privada servidor")
    print(f"    server.crt = Certificado servidor firmado por CA")
    print()

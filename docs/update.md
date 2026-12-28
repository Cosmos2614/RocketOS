# Actualizar RocketOS

La actualización 0.1.1 habilita el repositorio firmado desde
https://raw.githubusercontent.com/Cosmos2614/RocketOS-APT/main.
La infraestructura de GitHub sirve los archivos y APT comprueba las firmas
OpenPGP del archivo de RocketOS.

## Activar actualizaciones en RocketOS 0.1.0

Descarga el paquete [rocketos-release 0.1.1](https://github.com/Cosmos2614/RocketOS-APT/raw/refs/heads/main/pool/main/r/rocketos-release/rocketos-release_0.1.1_all.deb)
desde el repositorio oficial. Desde la carpeta de descarga ejecuta

```sh
sudo apt install ./rocketos-release_0.1.1_all.deb
sudo apt update
apt list --upgradable
sudo apt upgrade
```

El paquete instala el llavero público y la fuente APT. La huella de la clave es
`D940 6B3D D0CD 7D28 579F 0F62 D161 1768 F9CC 0885`.
Esta clave vence el 27 de diciembre de 2028 y requiere renovación antes de esa fecha.
Las imágenes 0.1.1 ya incluyen el paquete de configuración.

Si APT rechaza una firma, detén la actualización y revisa la clave y la dirección
del repositorio. Mantén activadas sus comprobaciones de autenticidad.

## Publicar una actualización

Construye los paquetes con una versión superior mediante `config/release.env`
o `ROCKETOS_VERSION`. Copia los paquetes al árbol `pool/` de RocketOS-APT,
regenera `Packages`, `Packages.gz` y `Release`, y firma el índice con la clave
de archivo. La clave privada se conserva fuera de ambos repositorios.

```sh
REPO_DIR=/ruta/RocketOS-APT \
ROCKETOS_GPG_KEY_FPR=D9406B3DD0CD7D28579F0F62D1611768F9CC0885 \
GNUPGHOME=/ruta/privada/del/llavero \
bash scripts/sign-repo.sh
```

Publica juntos los paquetes y sus índices firmados. El certificado X.509
MR-MARS.cer se usa por separado con rocketos-verify para archivos CMS.

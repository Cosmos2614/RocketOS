# Actualizar RocketOS

RocketOS distribuye sus paquetes propios (`rocketos-base`, el kernel, y futuras
actualizaciones) por un repositorio APT propio, no por un actualizador privilegiado
aparte. Nunca se actualiza nada de forma automática — el usuario decide cuándo.

## Habilitar el repositorio (una sola vez)

Instala el paquete `rocketos-release` (viene ya en la ISO/rootfs; si necesitas
instalarlo a mano, descárgalo de la última Release de GitHub):

```bash
sudo dpkg -i rocketos-release_*.deb
sudo apt update
```

Esto instala:
- La clave pública del repo en `/usr/share/keyrings/rocketos-archive-keyring.gpg`.
- La fuente APT en `/etc/apt/sources.list.d/rocketos.list`, apuntando a
  `https://<cuenta-de-github>.github.io/RocketOS-APT` — un repositorio de GitHub
  DEDICADO solo a servir el repo APT (vía GitHub Pages), separado del repo de
  código de RocketOS.

Nota: si tu imagen se construyó *sin* conocer aún la cuenta de GitHub definitiva
(por ejemplo, una build local antes de publicar), `rocketos-base` deja la fuente
en `/etc/apt/sources.list.d/rocketos.list.disabled` — renómbrala (quitando
`.disabled`) una vez sepas la URL real, o reinstala `rocketos-release` construido
con `ROCKETOS_GITHUB_ACCOUNT` correcto.

## Actualizar

```bash
sudo apt update && sudo apt full-upgrade
```

Igual que en cualquier Debian/Ubuntu. No hay comando propio de RocketOS: es APT
estándar, para que el sistema se comporte de forma predecible y no dependa de
herramientas propietarias.

## Verificar la firma del repo

El repositorio se firma con la clave GPG de RocketOS (nunca almacenada en el
propio repo — ver `scripts/sign-repo.sh`). `apt` verifica la firma
automáticamente al hacer `apt update`; si ves un aviso de firma no confiable,
no continúes y revisa que `rocketos-archive-keyring.gpg` sea el correcto antes de
instalar nada.

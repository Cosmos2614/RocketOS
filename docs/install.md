# Instalar RocketOS 0.1 "Ignition"

Hay dos formas de usar RocketOS: como distro de WSL2, o arrancando/instalando la
ISO live con entorno gráfico.

## Opción A — WSL2 (`wsl --import`)

Requisitos: Windows con WSL2 habilitado.

1. Construye (o descarga, cuando haya Release) `out/rootfs/RocketOS-rootfs.tar.gz`
   y `out/kernel/vmlinux`.
2. Copia el kernel al host:
   ```powershell
   mkdir C:\RocketOS\kernel
   copy out\kernel\vmlinux C:\RocketOS\kernel\vmlinux
   ```
3. Copia `config/wsl/.wslconfig` a `%UserProfile%\.wslconfig` (ajusta
   `memory`/`processors`/`swap` a tu equipo).
4. Importa la instancia:
   ```powershell
   wsl --import RocketOS C:\RocketOS\instancia RocketOS-rootfs.tar.gz
   ```
5. Reinicia WSL para que recoja el `.wslconfig` y el kernel:
   ```powershell
   wsl --shutdown
   wsl -d RocketOS
   ```
6. Dentro de RocketOS, el usuario `rocket` ya tiene `sudo` y pertenece al grupo
   `docker`. Verifica que systemd está activo:
   ```bash
   systemctl is-system-running
   ```

## Opción B — ISO live / instalación en disco

1. Construye (o descarga) `out/iso/RocketOS-0.1-Ignition-amd64.iso`.
2. Verifica la integridad:
   ```bash
   sha256sum -c RocketOS-0.1-Ignition-amd64.iso.sha256
   ```
3. Grábala en un USB (p. ej. con `dd`, Rufus o Ventoy) o móntala directamente en
   una máquina virtual.
4. Arranca desde el USB/ISO: entra a un escritorio XFCE en vivo, con red,
   Firefox y el instalador gráfico Calamares en el menú de aplicaciones.
5. Para instalar en disco de forma permanente, abre Calamares y sigue el
   asistente (particionado, usuario, zona horaria). El instalador que trae esta
   versión (0.1) es el genérico de Debian; el branding propio de RocketOS llega
   en la 0.2.

## Actualizar el sistema

Una vez el repositorio APT de RocketOS esté publicado (ver `docs/update.md`),
basta con:

```bash
sudo apt update && sudo apt full-upgrade
```

RocketOS nunca actualiza nada por sí solo ni ejecuta `apt upgrade`
automáticamente — la decisión de actualizar es siempre del usuario.

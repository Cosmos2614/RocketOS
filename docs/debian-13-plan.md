# Preparación de la migración a Debian 13

RocketOS 0.1.2 mantiene Debian 12 Bookworm. La revisión del 29 de diciembre
de 2026 encontró el kernel y los paquetes de la ISO al día respecto de las
fuentes configuradas. Bookworm conserva soporte LTS hasta el 30 de junio de
2028, con excepciones por paquete. Debian 13 Trixie es la siguiente base.

## Trabajo de la siguiente versión

1. Preparar una rama de migración y un perfil de construcción Trixie. Revisar
   los paquetes de firmware, escritorio, Docker y Calamares disponibles allí.
2. Construir los paquetes propios para esa base y publicar un índice firmado
   `dists/trixie`, conservando `dists/bookworm` para los usuarios actuales.
3. Adaptar y probar el instalador de Debian 13, incluida su configuración de
   fuentes finales y la retirada del instalador del sistema de destino.
4. Construir ISO y rootfs WSL; comprobar versiones, fuentes, firmas APT,
   dependencias y las limitaciones indicadas por check-support-status.
5. Validar instalación y arranque BIOS/UEFI, red, sonido y gráficos; probar
   Secure Boot y hardware físico. Validar la importación WSL2 en Windows.
6. Ensayar una actualización completa desde RocketOS 0.1.2 en una copia de
   prueba, revisar eliminaciones y cambios de configuración y documentar las
   copias de seguridad y la recuperación antes de ofrecerla a los usuarios.

La actualización 0.1.2 no sustituye las fuentes Bookworm por Trixie. El kernel
WSL fijado en kernel/sources.lock tiene un ciclo separado del kernel Debian
que usan la ISO y las instalaciones en disco.

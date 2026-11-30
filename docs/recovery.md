# Recuperación

**Preview.9:** consultar [endurecimiento](hardening.md) para el formato de respaldo nuevo, recuperación de temas y rollback de GRUB. Los detalles de preview.7 a continuación son históricos; usar su restore.sh para backups antiguos.

## GNOME

`restore.sh` restaura las rutas dconf respaldadas y algunos archivos de usuario, incluidas configuraciones GTK4, Kitty, Fastfetch, Btop y carpetas de Dhruva, Blur My Shell, Clipboard Indicator y Tiling Shell. También restaura la configuración de extensiones (solo las carpetas enumeradas en el instalador). Las modificaciones posteriores al respaldo en esas rutas se perderán. Guardar un backup adicional antes de restaurar. No revierte APT, Flatpak, archivos de temas/iconos o cambios de navegador predeterminado.

Las fuentes de entrada de teclado (`/org/gnome/desktop/input-sources/`) y sus atajos se incluyen en los respaldos creados desde preview.4. Los respaldos anteriores sin esa ruta no modifican las fuentes al restaurar.

Dock de emergencia:

```bash
gnome-extensions disable dhruva@narkagni
gnome-extensions enable ubuntu-dock@ubuntu.com
```

Cursor: `gsettings reset org.gnome.desktop.interface cursor-theme` y `gsettings reset org.gnome.desktop.interface cursor-size`; restaurar `~/.icons/default` desde backup. Cerrar sesión y entrar.

## Extras

Deshabilita una extensión que cause problemas (no elimina datos):

```bash
gnome-extensions disable blur-my-shell@aunetx
gnome-extensions disable clipboard-indicator@tudmotu.com
gnome-extensions disable tilingshell@ferrarodomenico.com
```

Si Ubuntu Tiling Assistant estaba activo antes, vuelve a habilitarlo (`gnome-extensions enable tiling-assistant@ubuntu.com`). Para recuperar Win+V o atajos anteriores, restaura el dconf respaldado; no borres todas las preferencias. El historial del portapapeles no forma parte del respaldo, y desactivar la extensión no garantiza que su caché previa se borre: usa la función de limpieza del gestor. Si Btop está abierto, ciérralo antes de restaurar su configuración.

## Plymouth

El respaldo está en `/var/backups/davooojkk-plymouth.*` (ruta impresa en el log). Para recuperar la selección anterior y regenerar el initramfs del kernel actual:

```bash
sudo ls -ld /var/backups/davooojkk-plymouth.*
bash scripts/restore-plymouth.sh /var/backups/davooojkk-plymouth.XXXXXXXX
```

Sustituye XXXXXXXX por la ruta real. No reinicies si falla update-initramfs. El tema anterior y el spinner del sistema no se sobreescriben; la copia derivada puede permanecer instalada tras restaurar. Si la animación no permite ver un mensaje, pulsa Esc para mostrar los mensajes de arranque si Plymouth responde. Si no puedes arrancar, usa la entrada de recuperación del kernel o el USB de Ubuntu; no formatees discos. La herramienta no modifica otros initramfs ni GRUB.

## GRUB

El log indica la ruta en `/var/backups/davooojkk-*`. Inspeccionar copia original de `/etc/default/grub` y `/etc/default/grub.d`. No editar `/boot/grub/grub.cfg` manualmente ni copiar desde otra máquina. `restore-grub.sh` con un backup de `theme` restaura el tema y, si el archivo existía al iniciar esa ejecución, también la capa de menú (`99-z-davooojkk-dualboot.cfg`); con un backup de `grub` restaura o retira la capa de menú.

Para desactivar las capas de configuración nuevas, si existen:

```bash
sudo mv /etc/default/grub.d/99-z-davooojkk-theme.cfg /etc/default/grub.d/99-z-davooojkk-theme.cfg.disabled
sudo mv /etc/default/grub.d/99-z-davooojkk-dualboot.cfg /etc/default/grub.d/99-z-davooojkk-dualboot.cfg.disabled
sudo update-grub
sudo grub-script-check /boot/grub/grub.cfg
```

Esto puede dejar WhiteSur o valores previos activos; para restaurar exactamente los ajustes, comparar y reponer los archivos respaldados (el instalador externo puede haber editado `/etc/default/grub`). No eliminar otros archivos sin identificar su propósito. Si Windows no aparece, no reiniciar hasta revisar `os-prober`, `efibootmgr` y configuración. Si Ubuntu no arranca, usar entrada UEFI o USB de recuperación. Nunca formatear EFI por este problema.

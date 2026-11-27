# Extra · Escritorio Black & Pink y NTFS

Estos pasos son complementarios; no son requisitos de GRUB. La sesión original usaba GNOME 50.1, Orchis Dark, WhiteSur Icons y Kitty. Verifica compatibilidad de cada extensión antes de instalarla. No se incluye la pantalla de bloqueo porque no quedó confirmada.

## Dock lateral automático

```bash
DOCK=org.gnome.shell.extensions.dash-to-dock
gsettings set "$DOCK" dock-position LEFT
gsettings set "$DOCK" extend-height false
gsettings set "$DOCK" dock-fixed false
gsettings set "$DOCK" autohide true
gsettings set "$DOCK" intellihide false
gsettings set "$DOCK" dash-max-icon-size 40
gsettings set "$DOCK" animation-time 0.25
gsettings set "$DOCK" show-delay 0.10
gsettings set "$DOCK" hide-delay 0.20
gsettings set "$DOCK" require-pressure-to-show false
```

Si falta una clave, consulta `gsettings list-keys "$DOCK"`. Para recuperar un dock visible, usa `dock-fixed true`, `autohide false` e `intellihide false`.

## Iconos y fuentes

- [Orchis](https://github.com/vinceliuice/Orchis-theme): consulta `./install.sh --help` y selecciona la variante dark/pink.
- [WhiteSur Icons](https://github.com/vinceliuice/WhiteSur-icon-theme): consulta el instalador para seleccionar pink. Aplica el nombre exacto instalado mediante `gsettings set org.gnome.desktop.interface icon-theme NOMBRE`.
- [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/releases): JetBrains Mono Nerd Font para Kitty.

## Kitty

Guarda tu `~/.config/kitty/kitty.conf` existente y copia `config/kitty.conf` del repo a esa ruta. Instala la fuente antes de aplicar. Recarga mediante Ctrl+Shift+F5 (atajo predeterminado) o reinicia Kitty. Para Fastfetch, instala el paquete y copia `config/fastfetch.jsonc` a `~/.config/fastfetch/config.jsonc` tras respaldar el anterior.

## NTFS en solo lectura

Si el log dice `volume is dirty`, el driver ntfs3 puede rechazar el montaje. Identifica la partición con `lsblk -f`; reemplaza `/dev/XXX` por la partición NTFS real, nunca por el disco completo.

```bash
sudo apt install ntfs-3g
sudo mkdir -p /mnt/disco
sudo mount -t ntfs-3g -o ro /dev/XXX /mnt/disco
nautilus /mnt/disco
```

Esto permite leer y copiar si el montaje tiene éxito. No fuerces el montaje en escritura ni formatees. Para reparar NTFS usa Windows y su herramienta chkdsk después del respaldo. El montaje manual se pierde al reiniciar.

## Dock alternativo con carpetas

Consulta [Dhruva Dock](07-dhruva-dock.md) para instalar el dock alternativo y restaurar Ubuntu Dock si es necesario.

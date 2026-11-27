# 03 · WhiteSur + Liquid Chrome

Instala el tema original desde el proyecto de vinceliuice:

```bash
sudo apt install git
 git clone --depth=1 https://github.com/vinceliuice/grub2-themes.git ~/grub2-themes
cd ~/grub2-themes
./install.sh --help
sudo ./install.sh -t whitesur -i white -s 1080p -b
```

Revisa el instalador antes de ejecutarlo con sudo. La variante 1080p es un punto de partida, no garantía de que el firmware soporte esa resolución. `videoinfo` se ejecuta en la consola GRUB (tecla C en su menú), no en Bash. Conserva `auto` si no sabes qué modos admite tu pantalla.

Comprueba la ubicación: `sudo find /boot /usr/share/grub -name theme.txt`. Regresa al repositorio Fortis y ejecuta `sudo bash scripts/tema.sh` (puedes pasar como argumento la carpeta original si es distinta). El script copia WhiteSur, preserva fuentes, iconos y selector y sustituye únicamente el fondo y el color del texto no seleccionado. El rosa neón proviene principalmente del wallpaper; no se promete un borde rosa hasta editar los recursos reales.

Para aplicar manualmente el fondo a una copia del tema, copia `assets/grub-wall-pink.png` junto a `theme.txt`, reemplaza la propiedad `desktop-image` por `desktop-image: "grub-wall-pink.png"` y conserva las demás propiedades. El archivo de activación debe incluir `GRUB_THEME` con la ruta absoluta, `GRUB_TERMINAL_OUTPUT="gfxterm"` y `GRUB_GFXMODE="auto"`.

```bash
sudo update-grub
sudo grep -n 'set theme=' /boot/grub/grub.cfg
sudo grub-script-check /boot/grub/grub.cfg
```

Busca `Found theme` y la ruta correcta. `grub-script-check` valida el script generado, no el diseño ni el renderizado del tema. Reinicia manualmente y revisa contraste, escalado y legibilidad. Si el tema no carga, consulta recuperación.

## Afinar el diseño

En `theme.txt`, `item_color` cambia el texto normal y `selected_item_color` el seleccionado. El borde y relleno del selector dependen de `selected_item_pixmap_style`, que referencia un conjunto de imágenes. Inspecciona el patrón real antes de editarlas y conserva sus transparencias y tamaños. No conviertas todo el selector a rosa sólido: eso fue lo que degradó la estética en la primera adaptación. Las fuentes GRUB son PF2, no TTF directamente.

El fondo incluido fue generado para este proyecto. El aspecto final depende de los recursos originales, la resolución y las entradas del menú.

# davooojkk assets

**BlackPink edition · v2.0.0-preview.9**

Postinstalación modular de Ubuntu Desktop + GNOME. No es una distribución, ISO ni instalador de particiones. No cambia el nombre del sistema operativo.

## Estado

Vista previa para Ubuntu 24.04/26.04 y GNOME 46–51 (objetivos, no certificación de compatibilidad). Se comprueba la versión real al iniciar. Wayland recomendado. El instalador y la estructura deben probarse en VM y laptop antes de publicar una release estable: criterios y evidencia en [salir de preview](docs/release.md).

## Inicio rápido

Desde una terminal GNOME, como usuario normal (no `sudo bash install.sh`):

```bash
bash install.sh --dry-run
bash install.sh
```

Sin argumentos y en una terminal se abre el **menú interactivo** (fzf; menú numerado si falta): eliges perfil, ves el resumen exacto y confirmas antes de que cambie cualquier cosa. `--menu` fuerza el menú (no se combina con perfil ni módulos). Sin terminal (CI, scripts) el comportamiento por flags queda intacto y no se pide confirmación.

Se utiliza el wallpaper local incluido. Verificar licencia antes de redistribuir (ver assets/README.md).

Por defecto (`--minimal`): shortcuts + keyboard + desktop + terminal + btop. Conserva BlackPink y Dhruva compatible. `--dev` añade el perfil de desarrollo (Node, npm, VS Code, OpenCode y CLI). `--full` recupera el perfil anterior con navegador, tienda y extensiones. `--native-gtk4` conserva GTK4 existente; `--low-effects` desactiva animaciones GNOME. El historial del portapapeles es opcional. `--cleanup` simula autoremove y ofrece limpieza con confirmación. No se eliminan kernels, Snap ni cachés personales. Ver [endurecimiento y medición](docs/hardening.md). Para seleccionar módulos:

```bash
bash install.sh --desktop --terminal --browser --store --keyboard --gestures --blur --clipboard --tiling --btop
# Después de importar datos a Brave Origin, si quieres eliminar Firefox:
bash install.sh --debloat
# Guardar trabajo y cerrar sesión, volver a entrar:
bash install.sh --finish
bash install.sh --doctor
```

`--finish` configura y activa Dhruva, Blur My Shell, Clipboard Indicator y Tiling Shell y Lockscreen Studio. No deshabilita Ubuntu Dock hasta confirmación visual. Los gestos avanzados se configuran desde las preferencias de la extensión; dependen del hardware y versión. No reinicia ni cierra sesión automáticamente.

Para reparar únicamente los atajos: `bash install.sh --shortcuts --keyboard`. Para comprobar sin modificar: `/usr/bin/python3 scripts/keybindings.py --check`. Win+V requiere Clipboard Indicator activo (`--clipboard`, relogin y `--finish`).

## Features

| Módulo | Qué hace |
|---|---|
| shortcuts | Atajos estilo Windows, detección de conflictos y verificación de valores GNOME |
| wallpaper | Aplica la imagen local a GNOME, convierte JPEG a PNG para GRUB |
| lockscreen | Lockscreen Studio: reloj, color, marca y control de blur; requiere --finish |
| desktop | Orchis Pink Dark GTK3/4 + libadwaita, WhiteSur Pink, acento rosa si existe, cursor Material Bibata Pink Rose, wallpaper, botones a izquierda, atajos y Dhruva |
| terminal | Kitty, JetBrainsMono Nerd Font, Fastfetch con marca davooojkk assets, monitor de sistema, atajos |
| browser | Brave Origin estable (`brave-origin`) mediante APT oficial, predeterminado; gratis en Linux (puede requerir activación inicial). No elimina Brave estándar existente. |
| store | Flatpak y Linux Theme Store de Flathub |
| keyboard | Español (Latinoamérica) y Portugués (Brasil/ABNT2); Super+Espacio y Super+Shift+Espacio, conserva otros teclados, distribución global |
| gestures | Tap-to-click, scroll de dos dedos, natural; extensión opcional compatible GNOME 49–51 |
| blur | Blur My Shell: panel, overview, carpetas y bloqueo, modo ahorro; sin blur de aplicaciones ni del dock de terceros |
| clipboard | Clipboard Indicator: Win+V, búsqueda, favoritos, 50 entradas, modo privado, persistencia solo de favoritos |
| tiling | Tiling Shell: Snap Assist, zonas, sugerencias, bordes rosa, márgenes de 8 px |
| btop | Monitor de sistema con tema BlackPink, mantiene otros ajustes |
| dev | Node 22 + npm de Ubuntu, VS Code, OpenCode con versión fijada y CLI para desarrollo (build-essential, fd, bat, fzf, tmux, neovim, uv, direnv, just, hyperfine, httpie, lazygit). Perfil `--dev`. |
| plymouth | Animación de inicio negra y rosa, logo propio, basada en el spinner nativo; confirmación y respaldo |
| debloat | Eliminar Firefox (Snap/APT) y juegos opcionales, individualmente y con confirmación |
| dualboot | Detectar Windows existente en UEFI, menú GRUB permanente, respaldo |
| grub-theme | WhiteSur + wallpaper BlackPink para GRUB, respaldo. Detecta otros sistemas con `os-prober` y activa el menú permanente solo entonces; con solo Ubuntu no toca el menú. |
| finish | Activar extensiones después de relogin |
| low-effects | Desactivar animaciones GNOME, reversible |
| cleanup | Simular autoremove y limpieza con confirmación |
| doctor | Diagnóstico sin modificaciones |

## Módulos nuevos / actualizar un equipo existente

```bash
bash install.sh --blur --clipboard --tiling --btop
# Cierra sesión y vuelve a entrar; después:
bash install.sh --finish
btop
```

Plymouth se puede aplicar sin dual boot:

```bash
bash install.sh --plymouth
```

No modifica GRUB ni particiones. Personaliza una copia del spinner instalado con animación rosa y marca davooojkk assets, mantiene el plugin nativo de mensajes y contraseña. Requiere Ubuntu con initramfs-tools y alternativa default.plymouth. Regenera solo el initramfs del kernel actual; no fuerza el parámetro splash. Antes de reiniciar, revisar el resultado y el respaldo; probar primero en VM, especialmente con cifrado. No es una modificación de GDM. [Guía de extras](docs/extras.md).

## Perfil de desarrollo

```bash
bash install.sh --dev --dry-run
bash install.sh --dev
```

Instala Node 22 y npm del repositorio de Ubuntu, VS Code (repositorio firmado de Microsoft; si ya está instalado no se toca), OpenCode `1.19.6` (tarball del release verificado con SHA-256, en `~/.opencode/bin`) y utilidades de línea de órdenes con `--no-install-recommends`: build-essential, pkg-config, git, gh, curl, jq, ripgrep, fd, bat, fzf, eza, zoxide, tmux, tree, neovim, sqlite3, pipx, shellcheck, lazygit, direnv, just, hyperfine, httpie, postgresql-client y uv.

El módulo respalda `~/.bashrc` y `~/.local/bin/{fd,bat,uv}` antes de tocarlos y añade un bloque delimitado en `~/.bashrc` para el PATH de OpenCode y los hooks de zoxide/direnv. El binario de OpenCode vive en `~/.opencode/bin` y no se copia en los respaldos (es grande y se reinstala con `--dev`); para quitarlo: `rm -rf ~/.opencode`. Para revertir: `bash restore.sh BACKUP`; después, `pipx uninstall uv` si no quieres conservarlo. Los paquetes APT no se desinstalan automáticamente.

## Teclados: Español LATAM y Português Brasil

Incluido por defecto; para aplicarlo sin reinstalar el escritorio:

```bash
bash install.sh --keyboard
```

Se agregan `latam` y `br` al inicio de la lista de fuentes de GNOME, sin borrar las demás. No se fuerza la fuente activa ni se cambia el idioma del sistema, la consola TTY o GDM. `Super+Espacio` cambia de teclado y `Super+Shift+Espacio` recorre en sentido inverso; la selección es global. Si hay más de dos fuentes, el atajo recorre todas. Para dejar únicamente las dos solicitadas y consultar la configuración, ver [Atajos y gestos](docs/shortcuts.md). El respaldo incluye las fuentes de entrada y los atajos.

## Dual boot opcional

**Windows y Ubuntu deben estar instalados y arrancar previamente.** Guardar clave BitLocker y USB de recuperación. No modifica particiones, no reinstala GRUB y no cambia el orden UEFI. No usar en modo Live o Legacy. Probar ambos sistemas antes de aplicar el tema.

```bash
bash install.sh --dualboot
# Revisar resultados; reiniciar manualmente y probar ambos sistemas.
bash install.sh --grub-theme
# Revisar resultados antes de reiniciar.
```

Si solo quieres tema GRUB en Ubuntu, puedes seleccionar `--grub-theme` sin `--dualboot`: el tema detecta otros sistemas con `os-prober` y, si hay uno, propone activar el menú permanente con confirmación; con solo Ubuntu deja el menú como está. La detección se hace **una sola vez al inicio de la instalación** y la reutilizan `--dualboot` y `--grub-theme`; si `--dualboot` se ejecuta con otro sistema ya detectado, salta el escaneo y pasa directo a configurar (sigue pidiendo confirmación y comprobando que sea Windows). Con `--auto-menu`, si hay otro sistema el menú permanente se activa sin preguntar (sigue con respaldo y rollback). La detección automática no sustituye el escaneo profundo de `--dualboot` (`efibootmgr`, `lsblk`, verificación de entrada de Windows en el menú).

## Personalización y límites

- Nautilus: GTK4/libadwaita usa enlaces a Orchis con `--gtk4` (predeterminado); puede afectar otras aplicaciones GTK4 y actualizaciones. Se respalda `~/.config/gtk-4.0`. Las aplicaciones sandbox pueden no respetar todos los temas.
- Cursor: busca el directorio XCursor Pink Rose con `left_ptr` real. Si no existe, se detiene; no declara éxito falso. Si el nombre cambia, ajustar detector. Algunas apps pueden necesitar relogin o configuración específica.
- Lockscreen: comparte wallpaper de GNOME cuando la versión lo admite; no cambia GDM ni promete eliminar el blur. Lockscreen Studio se instala con --lockscreen y se activa con --finish; requiere comprobar el bloqueo y desbloqueo reales.
- WhiteSur es iconografía inspirada en macOS; la variante Pink cambia también otros iconos, no se afirma que sean iconos oficiales Apple.
- No fuerza compatibilidad de extensiones, no elimina servicios esenciales, no borra perfiles de navegador, no hace `autoremove` automático.
- Temas git fijados a commits, cursor verificado con SHA-256, fuente verificada con el manifiesto de su release. Las extensiones se seleccionan por compatibilidad y registran su hash. Ver límites en docs/hardening.md.
- `--dry-run` solo muestra los módulos; no simula los comandos internos ni prueba el sistema.
- Colocar `assets/wallpaper.jpg` con licencia de redistribución antes de publicar. Se prioriza sobre `assets/blackpink.png` (compatibilidad). No hay descarga de respaldo. Plymouth mantiene fondo negro y spinner rosa nativo; no usa la fotografía a pantalla completa.

## Recuperación

Los logs y respaldos están en `~/.local/state/davooojkk-assets/backup-*`. Cada ejecución genera uno nuevo: usar el de **antes** del cambio que se quiere revertir, no necesariamente el más reciente.

```bash
ls -dt ~/.local/state/davooojkk-assets/backup-*
bash restore.sh /ruta/al/backup
```

Restaura ajustes GNOME y rutas gestionadas de preview.9, incluidos temas, fuentes y cursor. No desinstala paquetes ni revierte APT/Flatpak/arranque automáticamente. Para backups anteriores usa la versión original de restore.sh. Ver `docs/recovery.md` para GRUB, Plymouth y cursor. Revisar logs antes de compartir (pueden contener datos de máquina).

## Documentación

- [Atajos y gestos](docs/shortcuts.md)
- [Pruebas y roadmap](docs/testing.md)
- [Recuperación](docs/recovery.md)
- [Fuentes y licencias](docs/sources.md)

- [Extras BlackPink](docs/extras.md)

- [Endurecimiento, perfiles y medición](docs/hardening.md)

# 07 · Dhruva Dock

Dock alternativo con carpetas de aplicaciones, probado por el autor del setup en GNOME 50.1. No es necesario para el dual boot.

## Instalar

Desde la raíz del repositorio, en una sesión GNOME y sin sudo:

```bash
bash scripts/dhruva.sh
```

El script instala dependencias, guarda un respaldo con fecha y descarga el proyecto original. Revisa el instalador de terceros antes de autorizar su ejecución. Guarda tus trabajos y cierra sesión para que GNOME detecte la extensión.

```bash
gnome-session-quit --logout --no-prompt
```

Al volver a entrar:

```bash
gnome-extensions enable dhruva@narkagni
gnome-extensions info dhruva@narkagni
```

Solo después de comprobar que Dhruva funciona:

```bash
gnome-extensions disable ubuntu-dock@ubuntu.com
gnome-extensions prefs dhruva@narkagni
```

## Estética Black & Pink

Valores sugeridos (no son una exportación del equipo): posición izquierda, modo flotante, ocultamiento automático, iconos de 40 px, fondo #09090B, indicadores #FF007F, opacidad 85%, magnificación suave y discos y papelera ocultos.

Consulta las claves reales de la versión instalada:

```bash
SCHEMA="$HOME/.local/share/gnome-shell/extensions/dhruva@narkagni/schemas"
gsettings --schemadir "$SCHEMA" list-recursively org.gnome.shell.extensions.dhruva
```

## Carpetas

Prueba Ctrl + arrastrar una aplicación sobre otra en el dock; el gesto depende de la versión. Grupos sugeridos: Dev, Internet, Sistema y Media. No se exportaron los grupos reales del autor.

## Restaurar Ubuntu Dock

```bash
gnome-extensions disable dhruva@narkagni
gnome-extensions enable ubuntu-dock@ubuntu.com
```

Sustituye RUTA_RESPALDO por la ruta que imprimió el instalador:

```bash
dconf load /org/gnome/shell/extensions/dash-to-dock/ < RUTA_RESPALDO/dock.ini
gsettings set org.gnome.shell favorite-apps "$(cat RUTA_RESPALDO/favorites.txt)"
```

Opcionalmente, ejecuta `./manage.sh uninstall` desde la carpeta original de Dhruva.

## Referencias

- [Código fuente](https://github.com/NarkAgni/dhruva)
- [GNOME Extensions](https://extensions.gnome.org/extension/9495/dhruva/)

La instalación depende del proyecto externo y de la versión de GNOME. El script es una reconstrucción del procedimiento, no se ha ejecutado en una sesión GNOME de prueba.

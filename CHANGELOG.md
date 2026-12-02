## v2.0.0-preview.9 (experimental)

- Menú interactivo (`scripts/menu.sh`): sin argumentos y en terminal, el instalador pide perfil con fzf (fallback numerado si falta) y confirma el plan exacto antes de mutar; `--menu` lo fuerza. CI, scripts y `--dry-run` sin terminal no cambian de comportamiento; 7 escenarios nuevos en `tests/menu-plan.sh`.
- Perfil minimal/full, staging de temas, commits fijados, validación de archivos, fuentes selectivas y mantenimiento conservador.
- Nuevo perfil `--dev` con Node 22 + npm, VS Code, OpenCode fijado con SHA-256 y CLI de desarrollo; respaldo de `~/.bashrc`, `~/.local/bin` y `~/.opencode/bin`.
- Recuperación de rutas gestionadas y GRUB, cola de extensiones, métricas y pruebas de regresión.
- Rollback automático del instalador ante fallos (`restore.sh --yes`), CI única con ambas suites en 24.04 y la imagen actual.
- Eliminado el gitlink huérfano `davooojkk-assets/`; Nerd Fonts v3.5.1 y `libgtk-3-bin` declarado.
- Estabilidad: el tar del cursor (853 MB) ya no se rechaza, el rollback libera el bloqueo y no se dispara desde subprocesos, preflight de espacio/módulos/sudo, reintentos de red, `apt-get update` no fatal y `--store` tolerante a fallos.
- Rollback sobre EXIT: cualquier salida no cero (incluidos `die` y Ctrl+C) restaura el snapshot; `tests/fault-injection.sh` inyecta 13 escenarios de error y los verifica.
- `--grub-theme` detecta otros sistemas con `os-prober` y activa el menú permanente solo entonces (con confirmación); con solo Ubuntu no toca el menú. `restore-grub.sh` respeta la capa de menú preexistente.
- Detección de SO una sola vez por instalación (preflight) reutilizada por `--dualboot` y `--grub-theme`; `--auto-menu` activa el menú sin preguntar cuando hay otro sistema.
- Tiling Shell: radio de borde fijo; el radio "inteligente" dibujaba una elipse gigante con ventanas CSD (Chrome/Brave). El perfil se aplica al instalar `--tiling`, no solo en `--finish`.
- Nuevo `tests/sandbox-install.sh`: instalación completa en un HOME/D-Bus aislado con 24–31 comprobaciones y restauración.
- `tests/vm-smoke.sh` y `docs/release.md`: kit de validación real (instalación, `--finish`, métricas e informe) y criterios de salida a 2.0. CI explícita en 24.04/26.04 y sandbox semanal.
- Pendiente de validación en GNOME y VM UEFI; no es release estable.

## v2.0.0-preview.7
- Wallpaper local JPEG/PNG, conversión validada y módulo independiente.
- Lockscreen Studio compatible desde GNOME Extensions; configuración BlackPink, respaldo y coordinación con Blur My Shell.
- Clipboard: activar y comprobar Win+V incluso en una instalación existente.
- Incluye fixes de preview.6. Plymouth conserva spinner nativo personalizado.

# Changelog

## 2.0.0-preview.6

- Independiza `--shortcuts` y ejecuta atajos y teclado antes de temas; detecta colisiones en esquemas GNOME y atajos personalizados, conserva combinaciones no conflictivas y verifica los valores escritos. Diagnóstico de solo lectura. Pendiente prueba en sesión GNOME real.

## 2.0.0-preview.5

- Fix: detect actual case-sensitive Orchis-Pink-Dark theme name and verify GTK3/GTK4 CSS rather than relying on index.theme.

## 2.0.0-preview.4

Añade módulo `keyboard` al perfil predeterminado: XKB Español LATAM y Portugués Brasil, Super+Espacio y Super+Shift+Espacio, selección global y conservación de otras fuentes. Incorpora verificación, respaldo/restauración, diagnóstico y pruebas de combinación idempotente. No modifica locales del sistema.

## 2.0.0-preview.3

Añade Blur My Shell, Clipboard Indicator (Super+V, caché solo favoritos), Tiling Shell, Btop con tema BlackPink y Plymouth opcional derivado del spinner nativo. Configuración version-aware, respaldos de extensiones y Btop, recuperación específica de Plymouth, diagnóstico y pruebas estáticas actualizadas. Conserva Brave Origin y módulos anteriores. No validado aún en GNOME real ni durante el arranque.

## 2.0.0-preview.2

Replace standard Brave with stable Brave Origin via official APT; resolve its desktop launcher from the package, update diagnostics, debloat guard and documentation. Existing browser profiles are preserved.

## 2.0.0-preview

Rebuilt as davooojkk assets. Modular installer, explicit optional destructive actions, GTK4/libadwaita, cursor validation, dock, keyboard shortcuts, gesture support, theme store, browser, terminal, diagnostics and partial rollback. Pending end-to-end tests.

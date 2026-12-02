# Pruebas y roadmap

Preview.9: ejecutar `python3 tests/check-hardening.py` y consultar [matriz adicional](hardening.md). La CI ejecuta ambas suites en Ubuntu 24.04 y la imagen actual.

Estado: preview. Sin validación de escritorio ni de arranque real. La CI y las suites estáticas no equivalen a una instalación.

Matriz objetivo: Ubuntu 24.04 LTS / GNOME 46; Ubuntu 26.04 LTS / GNOME 50; Wayland; laptop con touchpad; VM UEFI con y sin Windows. Versiones intermedias solo si se validan.

Verificado sin instalar (preview.9):

- [x] Sintaxis Bash, compilación Python, `git diff --check` y ambas suites (`check-hardening`, `check-preview`).
- [x] Los 13 anclajes del actualizador coinciden con `954fc7c`; aplicación real sobre un clon limpio con rollback automático si fallan las pruebas.
- [x] Pines de Orchis/WhiteSur/grub2-themes iguales al HEAD de upstream; SHA-256 del cursor y de OpenCode comprobados contra el release; manifiesto de Nerd Fonts v3.5.1.
- [x] Las 6 extensiones tienen build para GNOME 50 (`shell-version` incluye 50) y pasan la validación de ZIP/UUID.
- [x] Dependencias APT declaradas disponibles en Ubuntu 26.04 (`libgtk-3-bin`, `git`, `curl`, `dconf-cli`, `pipx`...).
- [x] `--dry-run` de todos los perfiles, incluido `--dev`, sin mutar `$HOME`.

Instalación en sandbox (sin tocar el sistema):

```bash
bash tests/sandbox-install.sh                          # minimal + restore automático
bash tests/sandbox-install.sh --dev                    # incluye OpenCode real
SANDBOX_RUNS=2 bash tests/sandbox-install.sh --dev     # idempotencia
```

Usa un `$HOME` temporal, bus D-Bus/dconf privado y stubs de `sudo`, APT y GNOME; requiere red (temas, cursor, extensión y OpenCode reales) y no forma parte de la CI. Comprueba 24–31 condiciones (tema, iconos, cursor, GTK4, fuentes, wallpaper, gsettings, respaldo y restauración). Un workflow semanal (`sandbox.yml`) la ejecuta en `ubuntu-26.04`.

Validación real en VM/equipo de pruebas:

```bash
bash tests/vm-smoke.sh --profile minimal   # instala y genera informe + métricas
bash tests/vm-smoke.sh --after             # tras relogin: --finish y extensiones
```

Criterios de salida a 2.0 en [release.md](release.md).

Inyección de fallos (falla cerrada antes de mutar):

```bash
bash tests/fault-injection.sh --network
```

Comprueba: GNOME fuera de rango, sesión no GNOME, segunda ejecución concurrente (bloqueo), disco lleno en el preflight, módulo ausente y red caída (3 reintentos + rollback automático sin tocar temas).

Menú interactivo (perfil, plan y confirmación/cancelación, con fzf stubbed y fallback textual):

```bash
bash tests/menu-plan.sh
```

Checklist antes de 2.0 estable:

- [ ] Instalar perfil base en VM limpia y repetir instalación sin perder ajustes.
- [ ] Nautilus GTK4: barra lateral, carpetas rosas, hover, selección, menús, modo oscuro.
- [ ] Cursor Pink Rose visible en escritorio, GTK3/4, Brave Origin y Flatpak; hotspots correctos.
- [ ] Pantalla bloqueada: wallpaper coherente y desbloqueo correcto.
- [ ] Dock: animaciones, mostrar escritorio, carpetas, autohide y monitores.
- [ ] Teclados LATAM y Brasil: escribir ñ, ç y tildes; alternar con Super+Espacio y en sentido inverso, conservar fuentes previas y verificar recuperación.
- [ ] Todos los atajos sin conflictos y gestos probados físicamente.
- [ ] Linux Theme Store abre y puede descargar un tema.
- [ ] Brave Origin estable (`brave-origin`) funciona y es el navegador predeterminado antes de eliminar Firefox; comprobar activación gratuita si aparece.
- [ ] GRUB UEFI: dos sistemas arrancan, tema visible, recuperación sin Windows ausente.
- [ ] Restauración de configuración y pruebas de fallos de red.
- [x] Fijar versiones/hash de upstream; revisar licencias y ofrecer modo seguro sin override GTK4. (Queda el crédito exacto del wallpaper; ver `assets/wallpaper-credit.md`.)
- [ ] Instalar el perfil `--dev` en VM limpia: Node/npm, VS Code, OpenCode y CLI; comprobar el PATH tras relogin y que `pipx uninstall uv` desinstala limpio.

- [ ] Blur My Shell: panel, overview, bloqueo y capturas; verificar consumo de GPU y convivencia con Dhruva.
- [ ] Clipboard: Win+V, búsqueda, favoritos, modo privado, limpieza; verificar que el historial común no se guarda en disco y que se conservan otros atajos.
- [ ] Tiling Shell: ajuste por arrastre, Snap Assist, bordes rosa, 8 px, sugerencias, multimonitor; no quedan dos tilers activos y Win+flechas/Alt+Tab funcionan.
- [ ] Btop: tema, métricas, preferencias existentes y restauración.
- [ ] Plymouth: arranque y apagado, contraseña de cifrado, textos de emergencia, resolución baja, recuperación y arranque de otro kernel; probar fallo de update-initramfs.

Extras candidatos: selector de paletas, menú TUI, fzf, zoxide, bat, eza, Starship, perfiles laptop/dev/minimal, gestión de energía con herramientas nativas de GNOME, actualización de módulos y exportación de configuración sin datos personales. No instalar todo por defecto.

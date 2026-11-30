# Preview.9 · endurecimiento y medición

Estado: experimental. Ubuntu 24.04/26.04 GNOME son objetivos, no certificación. Ejecutar primero en VM. Nunca ejecutar el instalador completo con sudo.

- `bash install.sh --dry-run --minimal` / `--full` / `--dev`: muestra los módulos. Minimal conserva Orchis Pink Dark, WhiteSur, cursor rosa, wallpaper, Kitty, Btop, Dhruva compatible y atajos. Full añade los extras de preview.7. Dev añade Node 22 + npm, VS Code, OpenCode fijado y CLI de desarrollo. No desinstala extras ya presentes.
- `--dev`: instala solo lo que falta con `--no-install-recommends`; conserva un repositorio de VS Code existente y no sobrescribe claves distintas. OpenCode se descarga del release fijado y se verifica con SHA-256; el PATH y los hooks de zoxide/direnv van en un bloque delimitado de `~/.bashrc` que se respalda. El binario de OpenCode (`~/.opencode/bin`, ~215 MB) no se copia en los respaldos: se reinstala con `--dev` o se elimina con `rm -rf ~/.opencode`. `pipx install uv` queda fuera del respaldo de archivos: retirarlo con `pipx uninstall uv`.
- `--native-gtk4`: conserva configuración GTK4 existente; `--gtk4` (por defecto) mantiene el override BlackPink, con respaldo. `--low-effects` desactiva animaciones GNOME; Blur My Shell sigue siendo opt-in en minimal.
- `--cleanup`: solo simula autoremove y ofrece limpiar descargas APT o retirar sassc si se detectó como nuevo y la simulación solo propone ese paquete. No borra kernels, Snap, servicios ni cachés personales. Los temporales propios se eliminan con EXIT (no SIGKILL/apagón).
- Antes de mutar nada: comprueba que existan los módulos del plan, exige espacio libre (1,5 GB; 3,5 GB con `--dev`) y avisa si `sudo` pedirá contraseña. `apt-get update` no es fatal (usa índices en caché) y las descargas reintentan; `git fetch` tiene 3 intentos.
- El rollback automático se dispara en **cualquier salida distinta de cero** (fallo de comando, `die`, Ctrl+C/TERM), no en los fallos ocurridos dentro de subprocesos (`$(...)`); libera el bloqueo antes de restaurar y deja el log de la ejecución. Verificado con inyección de fallos (`tests/fault-injection.sh`).
- Los temas se preparan en staging con HOME/XDG aislados, sin sudo para instaladores externos. Las revisiones git se verifican y el cursor usa SHA-256 registrado por GitHub. Nerd Fonts valida el manifiesto del mismo release; no es una firma independiente. Extensiones GNOME se eligen por compatibilidad, se valida ZIP/UUID y se registra SHA-256; no se fijan de antemano todos los builds. Brave/Flatpak usan sus canales existentes.
- `restore.sh BACKUP` restaura rutas gestionadas de una ejecución, dconf y cola de extensiones, y crea un respaldo de seguridad previo. `--yes` omite la confirmación y lo usa el rollback automático del instalador cuando un módulo falla antes de `completed`. Para backups anteriores usa el restore de preview.7. No revierte paquetes, APT externos ni Flatpak. `bash scripts/uninstall.sh BACKUP` ofrece esa misma recuperación selectiva; revisar inventarios con `python3 scripts/package-review.py BACKUP`, no retirar paquetes por diferencia de listas. Para GRUB: `bash scripts/restore-grub.sh /var/backups/davooojkk-theme-XXXXXXXX` (o grub-XXXXXXXX). Plymouth conserva el mecanismo separado existente. No reiniciar tras error de arranque sin revisar.

## Medir, no adivinar

En una VM limpia y con snapshot, registrar `bash scripts/metrics.sh > antes.txt`. Instalar minimal, cerrar sesión, volver a entrar, ejecutar finish, esperar a que el sistema esté inactivo y repetir `bash scripts/metrics.sh > despues.txt`. Repetir con full desde el mismo snapshot inicial. Comparar memoria disponible, uso de disco, extensiones y tiempos de arranque; mantener hardware, kernel, aplicaciones y carga comparables. No deshabilitar servicios sin identificar su función y medir el efecto.

## Pruebas pendientes en VM

- Red interrumpida en cada descarga, paquetes no disponibles, poco disco, segunda ejecución, rollback y reinstalación.
- Verificar que el staging de temas no crea enlaces rotos, GTK3/4 y Nautilus, cursor, font fallback y que Dhruva funciona antes de deshabilitar Ubuntu Dock.
- Validar extensiones, bloqueo/desbloqueo, atajos, teclados, multimonitor, privacidad del clipboard y activación real; comprobar que los fallos quedan pendientes.
- VM UEFI Windows/Ubuntu con y sin cifrado: GRUB, Plymouth, recuperación, contraseña de disco y fallo de update-initramfs. No probar en equipo principal primero.
- Revisar licencias de wallpapers y recursos, firmas/hash de proveedores, compatibilidad de commits fijados y revisiones GNOME; no publicar como estable hasta completar esta matriz.

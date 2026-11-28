# Pruebas y roadmap

Estado: preview, sin validación de escritorio/arranque real. CI estática no equivale a pruebas de instalación.

Matriz objetivo: Ubuntu 24.04 LTS / GNOME 46; Ubuntu 26.04 LTS / GNOME 50; Wayland; laptop con touchpad; VM UEFI con y sin Windows. Versiones intermedias solo si se validan.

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
- [ ] Fijar versiones/hash de upstream; revisar licencias y ofrecer modo seguro sin override GTK4.

- [ ] Blur My Shell: panel, overview, bloqueo y capturas; verificar consumo de GPU y convivencia con Dhruva.
- [ ] Clipboard: Win+V, búsqueda, favoritos, modo privado, limpieza; verificar que el historial común no se guarda en disco y que se conservan otros atajos.
- [ ] Tiling Shell: ajuste por arrastre, Snap Assist, bordes rosa, 8 px, sugerencias, multimonitor; no quedan dos tilers activos y Win+flechas/Alt+Tab funcionan.
- [ ] Btop: tema, métricas, preferencias existentes y restauración.
- [ ] Plymouth: arranque y apagado, contraseña de cifrado, textos de emergencia, resolución baja, recuperación y arranque de otro kernel; probar fallo de update-initramfs.

Extras candidatos: selector de paletas, menú TUI, fzf, zoxide, bat, eza, Starship, perfiles laptop/dev/minimal, gestión de energía con herramientas nativas de GNOME, actualización de módulos y exportación de configuración sin datos personales. No instalar todo por defecto.

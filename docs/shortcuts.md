# Atajos y gestos

Super = tecla Windows. Los atajos se instalan con `bash install.sh --shortcuts` (incluido en desktop y terminal) antes de los temas. Las combinaciones en conflicto se desactivan conservando las demás; el instalador respalda dconf primero. Se verifican los valores de GNOME, no las pulsaciones físicas. Revisar conflictos y claves ausentes en el log. Para comprobar sin modificar: `/usr/bin/python3 scripts/keybindings.py --check`.

| Atajo | Acción |
|---|---|
| Super+Espacio | Siguiente distribución de teclado |
| Super+Shift+Espacio | Distribución anterior |
| Ctrl+Alt+T | Kitty |
| Super+E | Archivos |
| Super+Shift+S / Print | UI de capturas |
| Super+D | Mostrar escritorio |
| Super+L | Bloquear |
| Super+I | Configuración |
| Super+R / Alt+F2 | Ejecutar |
| Super+Tab | Overview |
| Super+izquierda/derecha | Ventanas en mitades |
| Super+arriba/abajo | Maximizar/restaurar |
| Alt+Tab / Alt+Shift+Tab | Cambiar apps |
| Alt+F4 | Cerrar |
| Ctrl+Shift+Esc | Monitor |

Los gestos nativos de GNOME Wayland incluyen overview, cambio de workspace y zoom en aplicaciones compatibles. El módulo gestures activa toque para clic, scroll natural y dos dedos. Si el hardware permite y GNOME >=49, se intenta instalar Window Gestures Revived. Después de relogin, `--finish` muestra su UUID y el comando `gnome-extensions prefs UUID`. Configurar manualmente las asignaciones, probar minimizar y mover ventanas; no se prometen gestos específicos de Windows sin probarlos. No usar herramientas X11 forzadas sobre Wayland.

Win+V: historial del portapapeles con Clipboard Indicator; Ctrl+Alt+Shift+V alterna modo privado en versiones que admiten esa clave. Se libera Win+V del panel de notificaciones conservando sus otros atajos. Tiling Shell añade zonas de arrastre y sugerencias; deja las flechas Win y Alt+Tab a GNOME. Ver docs/extras.md.

## Teclados

`bash install.sh --keyboard` configura XKB `latam` y `br`, conserva las fuentes anteriores y desactiva la selección por ventana. No instala paquetes de traducción ni modifica el idioma de la interfaz. GNOME administra la fuente activa y el indicador del panel.

Para limitar la lista a estos dos teclados (elimina otras fuentes de entrada del usuario):

```bash
gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'latam'), ('xkb', 'br')]"
```

Verificación:

```bash
gsettings get org.gnome.desktop.input-sources sources
gsettings get org.gnome.desktop.input-sources per-window
gsettings get org.gnome.desktop.wm.keybindings switch-input-source
gsettings get org.gnome.desktop.wm.keybindings switch-input-source-backward
```

Probar ambos atajos en una sesión GNOME. Si una extensión intercepta el atajo, revisar sus preferencias. Para volver a los valores previos, usar el respaldo del instalador.

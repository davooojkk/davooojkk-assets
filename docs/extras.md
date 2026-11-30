# Extras BlackPink

`bash install.sh --blur --clipboard --tiling --btop` instala los extras sin reinstalar el escritorio. Cierra sesión, vuelve a entrar y ejecuta `bash install.sh --finish`. Se seleccionan releases por versión GNOME desde extensions.gnome.org; no se fuerza compatibilidad. Una clave ausente se registra; verificar los resultados con `--doctor`. Si se omite una extensión por incompatibilidad, el resto del perfil puede continuar.

## Blur My Shell
Panel, overview, carpetas de aplicaciones, captura y bloqueo. Se usa el pipeline disponible de la versión; sigma 30 y brillo 0.60 se configuran donde el esquema los admite, sin reemplazar pipelines personalizados. Se limita blur de aplicaciones y Dash-to-Dock para evitar conflictos y consumo; Dhruva controla su propia apariencia. En caso de problemas gráficos, deshabilitar la extensión.

## Clipboard Indicator
Super+V abre el historial (hasta 50 entradas, búsqueda, fijar, eliminar). Ctrl+Alt+Shift+V activa el modo privado en versiones compatibles. El perfil solicita caché solo de favoritos y desactiva imágenes en caché; no promete que una app nunca capture texto sensible. Los favoritos pueden persistir; limpiar historial, no fijar secretos, activar privado antes de copiar claves. El modo privado no limpia historial existente. El perfil no borra caches anteriores. Seleccionar una entrada la copia al portapapeles; pegar con Ctrl+V. Las funciones que varían por versión se registran al aplicar ajustes. Se conserva el resto de los atajos del panel de notificaciones.

## Tiling Shell
Arrastrar una ventana a borde/parte superior para zonas, usar indicador de panel para elegir layouts. Sugiere otras ventanas para ocupar espacios libres. Márgenes de 8 px y borde rosa de 2 px donde se admite. Conserva Win+flechas y Alt+Tab del sistema, no fuerza tiling automático. Ubuntu trae Tiling Assistant: el instalador intenta deshabilitarlo solo al confirmar que el nuevo está activo. Verifica con `gnome-extensions list --enabled` y no uses dos tilers.

El radio "inteligente" del borde (`enable-smart-window-border-radius`) se deja **desactivado**: muestrea el alpha del borde de la ventana y con ventanas CSD (Chrome/Brave) puede calcular un radio igual a media altura y dibujar una **elipse gigante** en pantalla. Con radio fijo (11 px) el borde rosa sigue viéndose bien. El perfil se aplica al instalar `--tiling` y se reaplica en `--finish`. Para volver a probarlo:

```bash
S=~/.local/share/gnome-shell/extensions/tilingshell@ferrarodomenico.com/schemas
gsettings --schemadir "$S" set org.gnome.shell.extensions.tilingshell enable-smart-window-border-radius true
gnome-extensions disable tilingshell@ferrarodomenico.com && gnome-extensions enable tilingshell@ferrarodomenico.com
```

Si no quieres borde: `... set org.gnome.shell.extensions.tilingshell enable-window-border false`.

## Btop
`btop` en Kitty o cualquier terminal; tema `davooojkk-blackpink`. Se respaldan ajustes previos. Salir de Btop antes de instalar/reconfigurar. La disponibilidad de métricas de GPU depende del hardware y compilación.

## Plymouth
`bash install.sh --plymouth` es opcional. El generador crea una variante del spinner `two-step` local, recolorea frames, crea una marca PNG transparente y cambia el fondo. Se mantienen sus elementos de contraseña, mensajes y plugin. No se incluyen frames de terceros en el repo. No se modifica GRUB, no se fuerza splash, no se actualizan todos los kernels. Se conserva el estado original de la alternativa y se intenta rollback automático si falla la activación. Ver recuperación. No ejecutar en un sistema sin USB de recuperación; primero probar en VM, incluidas contraseñas de cifrado y resoluciones distintas. No se ha probado aún el arranque real.

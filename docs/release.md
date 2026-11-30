# Salir de preview: criterios para 2.0.0

La etiqueta "preview" se debe a que falta **evidencia en hardware real**, no a deuda de código.
Lo que ya está cubierto de forma automática: sintaxis, ShellCheck, ambas suites, pines y
hashes de upstream, compatibilidad de extensiones con GNOME 50, `--dry-run` de todos los
perfiles, instalación en sandbox aislado y restauración.

Para publicar una release estable hay que completar y adjuntar evidencia de estas cinco áreas.

## 1. VM limpia (bloqueante)

Ubuntu 24.04 (GNOME 46) y 26.04 (GNOME 50), con snapshot inicial y red funcionando.

```bash
# En la VM, dentro del repo:
bash tests/vm-smoke.sh --minimal
bash tests/vm-smoke.sh --full
bash tests/vm-smoke.sh --dev
# Cerrar sesión, entrar y completar extensiones:
bash tests/vm-smoke.sh --after
# Repetir la instalación sobre el sistema ya configurado:
bash tests/vm-smoke.sh --minimal
# Probar recuperación:
bash restore.sh "$(cat ~/.local/state/davooojkk-assets/latest-backup)"
```

Se considera aprobado si: las cuatro corridas terminan sin `ERROR`, el informe sale sin
`FAIL`, la segunda instalación conserva ajustes y `restore.sh` deja el sistema como estaba.

## 2. Escritorio real (bloqueante)

Checklist visual de `docs/testing.md`: Nautilus GTK4, cursor Pink Rose, bloqueo/desbloqueo,
dock Dhruva, Blur, Clipboard (Win+V y modo privado), Tiling (Snap Assist, bordes, dos tilers),
Btop, Kitty/Fastfetch, teclados LATAM/BR y atajos sin conflictos. Adjuntar capturas.

## 3. Arranque (bloqueante solo para los módulos de arranque)

Si se publican `dualboot`, `grub-theme` o `plymouth`, probar en VM UEFI con y sin cifrado:
arranque de ambos sistemas, tema GRUB visible, animación de Plymouth, contraseña de disco,
arranque de otro kernel y `scripts/restore-grub.sh` / `scripts/restore-plymouth.sh`.

## 4. Rendimiento y mantenimiento

`bash scripts/metrics.sh > antes.txt` con la VM recién creada, instalar, reiniciar sesión,
esperar a que el sistema esté inactivo y repetir en `despues.txt`. Comparar memoria, disco,
extensiones activas y `systemd-analyze`. Guardar ambos archivos con la evidencia.

## 5. Licencias y publicación

- [ ] `assets/wallpaper-credit.md` con autor, URL y licencia verificadas.
- [ ] Revisar licencias de temas, iconos, cursor y fuentes (enlaces en `docs/sources.md`).
- [ ] `CHANGELOG.md` sin la marca "experimental" y con fecha.
- [ ] `README.md`: estado y versión actualizados (`v2.0.0`).
- [ ] CI verde en `ubuntu-24.04` y `ubuntu-26.04`.
- [ ] Tag `v2.0.0` y notas de release con los límites conocidos.

## Evidencia mínima aceptable

| Área | Evidencia |
|---|---|
| VM | informes de `tests/vm-smoke.sh` (minimal, full, dev, segunda ejecución, restore) |
| Escritorio | capturas + checklist de `docs/testing.md` marcado |
| Arranque | capturas de GRUB/Plymouth y resultado de los scripts de recuperación |
| Rendimiento | `antes.txt` y `despues.txt` |
| Licencias | `assets/wallpaper-credit.md` completo |

Sin estas cinco filas la release sigue siendo preview, aunque el código esté estable.

# 05 · Diagnóstico y recuperación

Ejecuta `bash scripts/diagnostico.sh` desde el repo. No publica nada; revisa datos sensibles antes de compartir la salida.

| Síntoma | Comprobación |
|---|---|
| Menú no aparece | Archivos `/etc/default/grub.d/*.cfg`, timeout y orden UEFI |
| Windows no aparece | `sudo os-prober`, `sudo efibootmgr -v`, ruta EFI real; comprobar apagado completo de Windows |
| Tema no aparece | `sudo update-grub` debe anunciar Found theme; comprobar `set theme=` |
| Fondo negro sin diseño | Verificar `desktop-image`, existencia y formato PNG, modo gráfico y ubicación del tema |
| `videoinfo` no existe | Usar tecla C en GRUB, no terminal Bash; Esc para volver |

## Volver al tema anterior

Desde Ubuntu, retira únicamente el archivo de activación Fortis:

```bash
sudo mv /etc/default/grub.d/99-fortis-theme.cfg /etc/default/grub.d/99-fortis-theme.cfg.disabled
sudo update-grub
sudo grub-script-check /boot/grub/grub.cfg
```

Si el instalador WhiteSur había configurado un tema en `/etc/default/grub`, ese tema volverá a usarse. Para modo texto crea un archivo adicional con `GRUB_THEME=""` y `GRUB_TERMINAL="console"`, luego regenera. Revisa posibles ajustes posteriores que lo sobrescriban.

Los scripts imprimen rutas de respaldo bajo `/var/backups/fortis-*`. Para restaurar, inspecciona la copia, repón solo los archivos modificados y elimina los archivos nuevos que no estaban en ella. Ejecuta `update-grub` y `grub-script-check`. No copies el grub.cfg de otra máquina.

Si Ubuntu no arranca, prueba las opciones avanzadas de GRUB o la entrada Ubuntu del menú UEFI. Windows puede iniciarse por su propia entrada UEFI; BitLocker podría solicitar la clave. Si ninguna ruta funciona, usa el USB de Ubuntu para recuperar datos y pide asistencia con el esquema real de particiones antes de reinstalar un gestor. No formatees EFI.

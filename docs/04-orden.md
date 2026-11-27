# 04 · Windows como segunda opción (opcional)

Con os-prober, el orden habitual es Ubuntu, opciones avanzadas, pruebas de memoria, Windows y UEFI. Un script `06_windows_custom` coloca Windows **antes** de Ubuntu; `11_windows_custom` lo coloca después de todo `10_linux`, incluido su submenú. No garantiza la segunda posición.

La opción conservadora es mantener la detección automática. Para un orden exacto, se puede usar un generador local que reorganice la salida de `10_linux` e inserte la entrada Windows existente antes del submenú. Es una modificación avanzada dependiente de la distribución; no se automatiza aquí para no desactivar generadores de kernels o recuperación sin validar el equipo.

Si solo quieres ocultar tests de memoria, identifica el script con `ls -l /etc/grub.d/` y desactiva únicamente su permiso de ejecución, previa copia de seguridad. No desactives `10_linux`. Los paquetes pueden restaurar permisos al actualizar.

Verifica siempre el orden con:

```bash
sudo grep -E '^(menuentry|submenu) ' /boot/grub/grub.cfg
```

No edites `/boot/grub/grub.cfg` directamente: se regenera. No desactives os-prober hasta que exista otra entrada de Windows verificada. Mantener las opciones avanzadas es más importante que el orden estético.

# 01 · Desde cero: Windows + Ubuntu

Esta ruta asume Windows ya instalado en un equipo UEFI/GPT. Si el disco está vacío, instala primero Windows desde el medio oficial y después Ubuntu. No es una guía para BIOS Legacy, RAID ni particionado cifrado manual.

1. Haz backup externo de archivos de ambos sistemas y crea medios de recuperación. Guarda la clave BitLocker fuera del equipo. Comprueba `msinfo32` (modo BIOS: UEFI) y Administración de discos (GPT). No cambies TPM, Secure Boot ni modo SATA por ensayo y error.
2. Descarga Ubuntu Desktop desde https://ubuntu.com/download/desktop y verifica su checksum según las instrucciones oficiales. Crea un USB arrancable con una herramienta de escritura de imágenes; el USB seleccionado se borrará.
3. Desde Windows, desactiva Inicio rápido o, si aceptas perder la hibernación, ejecuta como administrador `powercfg /h off`. Comprueba BitLocker: si el instalador pide desactivarlo, sigue la guía oficial y espera el descifrado; suspender protección no equivale a descifrar. En equipos administrados consulta a TI.
4. Si necesitas liberar espacio, reduce el volumen de Windows desde Administración de discos. Deja el espacio sin asignar; no borres EFI, MSR ni recuperación. Reserva suficiente espacio para tus programas y datos (por ejemplo, 80–120 GB si cabe).
5. Apaga Windows completamente (`shutdown /s /t 0`). Arranca el USB en modo UEFI desde el menú del firmware. Prueba Ubuntu y verifica que reconoce el disco y Windows.
6. Elige instalar Ubuntu junto a Windows Boot Manager si el instalador ofrece esa opción. Revisa el resumen de cambios de disco antes de confirmar. Si no aparece, detente: no elijas borrar disco ni improvises particiones. Sigue la documentación oficial para tu caso.
7. Retira el USB cuando se indique. Comprueba que Ubuntu inicia y que Windows sigue disponible desde el menú UEFI. Revisa cifrado y protección de Windows tras verificar ambos arranques.

Referencia: https://ubuntu.com/desktop/docs/en/latest/tutorial/install-ubuntu-desktop/

Siguiente: [configurar GRUB](02-dual-boot.md).

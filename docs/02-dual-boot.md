# 02 · Menú permanente de GRUB

Desde Ubuntu instalado:

```bash
sudo apt update
sudo apt install os-prober efibootmgr
sudo os-prober
sudo efibootmgr -v
lsblk -f
```

Confirma que Windows Boot Manager y Ubuntu existen. Los nombres `/dev/sdb1` y UUID varían: no copies identificadores de otro equipo. En UEFI, el gestor Ubuntu suele apuntar a `\\EFI\\ubuntu\\shimx64.efi`; Windows a `\\EFI\\Microsoft\\Boot\\bootmgfw.efi`.

Desde la raíz del repo: `sudo bash scripts/dualboot.sh`. El equivalente manual es respaldar `/etc/default/grub` y `/etc/default/grub.d`, copiar `config/99-dualboot.cfg` a `/etc/default/grub.d/99-dualboot.cfg` y ejecutar:

```bash
sudo update-grub
sudo grub-script-check /boot/grub/grub.cfg
sudo grep -E '^(menuentry|submenu) ' /boot/grub/grub.cfg
```

`GRUB_TIMEOUT=-1` espera una elección manual. `GRUB_TIMEOUT_STYLE=menu` muestra el menú; `GRUB_DEFAULT=0` selecciona la primera entrada. `GRUB_DISABLE_OS_PROBER=false` habilita detección de otros sistemas: úsalo únicamente con discos y sistemas de confianza. El timeout de `efibootmgr` corresponde al firmware, no al menú GRUB.

Reinicia solo si la configuración es correcta. Prueba Ubuntu y Windows. Si el firmware inicia Windows directamente, selecciona Ubuntu en su menú UEFI y ajusta el orden allí, conservando las demás entradas. No copies un BootOrder de otro equipo.

Si Windows no aparece, no desactives os-prober ni inventes una entrada; consulta recuperación. Para esperar 10 segundos en vez de indefinidamente, edita `GRUB_TIMEOUT=10` y `GRUB_RECORDFAIL_TIMEOUT=10` en el archivo adicional y regenera.

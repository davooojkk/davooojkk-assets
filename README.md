# FORTIS TI // DAVY ASSETS

![Ubuntu](https://img.shields.io/badge/Ubuntu-26.04_LTS-FF007F?style=flat-square) ![UEFI](https://img.shields.io/badge/Boot-UEFI%20%2F%20GRUB-09090B?style=flat-square) ![Theme](https://img.shields.io/badge/Theme-WhiteSur%20Liquid%20Chrome-FF007F?style=flat-square)

Guía en español para instalar Ubuntu junto a Windows, configurar un menú GRUB permanente y personalizarlo con WhiteSur y un fondo Liquid Chrome negro y rosa neón. Todo lo relativo a GRUB se realiza desde la terminal.

![Wallpaper Fortis](assets/grub-wall-pink.png)

> La imagen es el wallpaper incluido, no una captura del menú final.

## Ruta de instalación

| Paso | Documento |
|---|---|
| 01 | [Preparar Windows e instalar Ubuntu](docs/01-instalacion.md) |
| 02 | [Configurar dual boot y menú permanente](docs/02-dual-boot.md) |
| 03 | [Instalar WhiteSur y aplicar Liquid Chrome](docs/03-tema.md) |
| 04 | [Orden opcional: Ubuntu, Windows, recuperación](docs/04-orden.md) |
| 05 | [Diagnóstico y recuperación](docs/05-recuperacion.md) |
| Extra | [Personalización de escritorio y acceso NTFS](docs/06-extras.md) |
| Extra | [Dhruva Dock y carpetas de aplicaciones](docs/07-dhruva-dock.md) |

## Inicio rápido (Ubuntu y Windows ya instalados)

Desde la raíz de este repositorio:

```bash
sudo apt update
sudo apt install git os-prober efibootmgr
bash scripts/diagnostico.sh
sudo bash scripts/dualboot.sh
```

Revisa que Windows aparezca en el menú generado. Reinicia y prueba ambos sistemas antes de personalizar.

```bash
git clone --depth=1 https://github.com/vinceliuice/grub2-themes.git ~/grub2-themes
cd ~/grub2-themes
sudo ./install.sh -t whitesur -i white -s 1080p -b
```

Regresa a la raíz de este repositorio y ejecuta:

```bash
sudo bash scripts/tema.sh
```

Comprueba la salida antes de reiniciar. El script conserva la estructura gráfica del tema y crea una variante independiente. Para un resultado más discreto, no recolorea los PNG del selector.

## Entorno y alcance

El registro original corresponde a Ubuntu 26.04.1 LTS, GNOME 50.1, GRUB 2.14 y una instalación UEFI con Windows detectado. El menú y el fondo personalizado funcionaron en ese equipo. Los scripts de este repositorio son una reconstrucción revisada, no una copia de la configuración final del equipo ni una prueba real de arranque. No se presupone el nombre de disco ni UUID de otros equipos. La edición exacta de Windows no se confirmó.

No se formatean discos, reinstala GRUB ni modifica la partición EFI mediante los scripts. Aun así, modificar el arranque requiere copia de seguridad, acceso al menú UEFI y medio de recuperación. Si usas BitLocker, guarda la clave de recuperación antes de comenzar. No ejecutes los scripts en una sesión live ni en un equipo BIOS/Legacy.

## Identidad visual

Negro `#000000`, rosa neón `#FF007F`, rosa claro `#FF80BF`, blanco rosado `#F4E4EF`. El fondo fue generado con IA para este proyecto. WhiteSur es un proyecto externo de [vinceliuice](https://github.com/vinceliuice/grub2-themes); se instala desde su repositorio y conserva su licencia original. No redistribuimos sus archivos.

## Referencias

- [Instalación oficial de Ubuntu Desktop](https://ubuntu.com/desktop/docs/en/latest/tutorial/install-ubuntu-desktop/)
- [Manual GNU GRUB](https://www.gnu.org/software/grub/manual/grub/grub.html)
- [Configuración de GRUB](https://www.gnu.org/software/grub/manual/grub/html_node/Simple-configuration.html)
- [WhiteSur / grub2-themes](https://github.com/vinceliuice/grub2-themes)

## Contribuciones

Reporta la versión de Ubuntu, GRUB, modo de arranque y pasos para reproducir el problema. No publiques claves de BitLocker, UUID, nombres de usuario ni logs privados sin revisarlos. Consulta [CONTRIBUTING.md](CONTRIBUTING.md).

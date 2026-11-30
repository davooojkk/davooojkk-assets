sudo apt install -y flatpak
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub io.github.debasish_patra_1987.linuxthemestore || warn 'Linux Theme Store not installed; retry later with: bash install.sh --store'

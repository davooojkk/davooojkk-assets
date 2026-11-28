# Brave Origin stable, using the official Brave APT repository.
sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
sudo apt update
sudo apt install -y brave-origin
# Resolve the actual desktop launcher from the installed Origin package.
origin_desktop=$(dpkg-query -L brave-origin | awk '/^\/usr\/share\/applications\/[^/]+\.desktop$/ && !found {print; found=1}')
[[ -n $origin_desktop && -f $origin_desktop ]] || die 'Brave Origin desktop launcher not found.'
xdg-settings set default-web-browser "${origin_desktop##*/}"
if [[ $(xdg-settings get default-web-browser) != "${origin_desktop##*/}" ]]; then
 warn 'Could not verify Brave Origin as the default browser; check GNOME default apps.'
fi
printf '%s\n' 'Brave Origin installed. On first launch select Proceed with Origin for free on Linux if prompted.'
# Do not remove existing Brave Browser or profiles automatically.

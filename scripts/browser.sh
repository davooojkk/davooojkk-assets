work=$(mktemp -d "$WORK_ROOT/browser.XXXXXXXX")
download https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg "$work/key.gpg"
download https://brave-browser-apt-release.s3.brave.com/brave-browser.sources "$work/brave.sources"
# Do not overwrite an existing source or keyring if it differs; manual review for key rotation.
key=/usr/share/keyrings/brave-browser-archive-keyring.gpg
sourcefile=/etc/apt/sources.list.d/brave-browser-release.sources
if [[ -e $key || -L $key ]]; then [[ ! -L $key ]] && cmp -s "$work/key.gpg" "$key" || die 'Existing Brave keyring differs; review upstream manually.'; fi
if [[ -e $sourcefile || -L $sourcefile ]]; then [[ ! -L $sourcefile ]] && cmp -s "$work/brave.sources" "$sourcefile" || die 'Existing Brave source differs; review manually.'; fi
if [[ ! -e $key ]]; then sudo install -m 644 "$work/key.gpg" "$key"; fi
if [[ ! -e $sourcefile ]]; then sudo install -m 644 "$work/brave.sources" "$sourcefile"; fi
sudo apt-get update
sudo apt-get install -y brave-origin
origin_desktop=$(dpkg-query -L brave-origin | awk '/^\/usr\/share\/applications\/[^/]+\.desktop$/ && !found {print; found=1}')
[[ -n $origin_desktop && -f $origin_desktop ]] || die 'Brave Origin desktop launcher not found.'
for p in .config/mimeapps.list .local/share/applications/mimeapps.list; do [[ ! -L "$HOME/$p" ]] || die "Refusing MIME symlink: $p"; done
xdg-settings set default-web-browser "${origin_desktop##*/}"
if [[ $(xdg-settings get default-web-browser) != "${origin_desktop##*/}" ]]; then warn 'Could not verify Brave default browser.'; fi
printf '%s\n' 'Brave Origin installed. Existing browser profiles retained.'

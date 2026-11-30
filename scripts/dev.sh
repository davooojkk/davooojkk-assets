# Developer profile: Node, VS Code, OpenCode and light CLI tooling.
# Packages use --no-install-recommends; only user files are backed up and nothing foreign is overwritten.
OPENCODE_VERSION=1.19.6
OPENCODE_SHA256_X64=47734e08968b30cc22a0bffb6d9feeed76ad4aa743213a12122040392d09a057

dev_apt=(
 build-essential pkg-config git gh curl wget unzip jq ripgrep fd-find fzf bat eza zoxide
 tmux tree neovim sqlite3 pipx shellcheck lazygit direnv just hyperfine httpie
 postgresql-client nodejs npm
)
available=()
for pkg in "${dev_apt[@]}"; do
 if package_installed "$pkg" || LC_ALL=C apt-cache policy "$pkg" 2>/dev/null | grep -q 'Candidate: [^(]'; then
  available+=("$pkg")
 else warn "Package unavailable in APT: $pkg"; fi
done
if ((${#available[@]})); then sudo apt-get install -y --no-install-recommends "${available[@]}"; fi

# Debian/Ubuntu rename these binaries; expose the expected names without sudo.
for pair in fd:fdfind bat:batcat; do
 name=${pair%%:*}; real=${pair##*:}
 if command -v "$real" >/dev/null && ! command -v "$name" >/dev/null; then
  backup_path ".local/bin/$name"
  mkdir -p "$HOME/.local/bin"
  ln -sfn "$(command -v "$real")" "$HOME/.local/bin/$name"
 fi
done

# VS Code: keep an existing Microsoft repository or install the signed one, never overwrite a different key.
if package_installed code; then
 echo 'VS Code already installed; repository untouched.'
else
 work=$(mktemp -d "$WORK_ROOT/vscode.XXXXXXXX")
 keyring=/usr/share/keyrings/microsoft.asc
 sourcefile=/etc/apt/sources.list.d/vscode.sources
 if [[ -e $sourcefile || -L $sourcefile ]]; then
  [[ ! -L $sourcefile ]] || die 'Refusing symlinked VS Code source file.'
  grep -q 'packages.microsoft.com/repos/code' "$sourcefile" || die 'Existing VS Code source differs; review manually.'
 elif grep -rqs 'packages.microsoft.com/repos/code' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null; then
  echo 'Existing Microsoft VS Code repository detected; keeping it.'
 else
  download https://packages.microsoft.com/keys/microsoft.asc "$work/microsoft.asc"
  if [[ -e $keyring || -L $keyring ]]; then
   [[ ! -L $keyring ]] && cmp -s "$work/microsoft.asc" "$keyring" || die 'Existing Microsoft keyring differs; review upstream manually.'
  else
   sudo install -m 644 "$work/microsoft.asc" "$keyring"
  fi
  cat > "$work/vscode.sources" <<'CFG'
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Signed-By: /usr/share/keyrings/microsoft.asc
CFG
  sudo install -m 644 "$work/vscode.sources" "$sourcefile"
 fi
 sudo apt-get update
 sudo apt-get install -y --no-install-recommends code
fi
command -v code >/dev/null || die 'VS Code command not available after installation.'

# OpenCode: pinned release tarball, integrity check and user-level install with a managed PATH block.
work=$(mktemp -d "$WORK_ROOT/opencode.XXXXXXXX")
case $(uname -m) in
 x86_64) arch=x64;;
 aarch64) arch=arm64;;
 *) die 'OpenCode: unsupported architecture.';;
esac
target="opencode-linux-$arch"
if [[ $arch == x64 ]] && ! grep -qwi avx2 /proc/cpuinfo; then target="$target-baseline"; fi
download "https://github.com/anomalyco/opencode/releases/download/v$OPENCODE_VERSION/$target.tar.gz" "$work/opencode.tar.gz"
if [[ $target == opencode-linux-x64 ]]; then
 printf '%s  %s\n' "$OPENCODE_SHA256_X64" "$work/opencode.tar.gz" | sha256sum -c -
else warn "OpenCode $target has no pinned hash; only the downloaded hash is recorded."; fi
mkdir "$work/unpack"
python3 "$ROOT/scripts/extract-cursor.py" "$work/opencode.tar.gz" "$work/unpack"
# The binary is a large re-downloadable program, not managed configuration: it is not copied into backups.
mkdir -p "$HOME/.opencode/bin"
[[ ! -L "$HOME/.opencode/bin" && ! -L "$HOME/.opencode/bin/opencode" ]] || die 'Refusing symlinked OpenCode path.'
install -m 755 "$work/unpack/opencode" "$HOME/.opencode/bin/opencode.new"
mv -fT -- "$HOME/.opencode/bin/opencode.new" "$HOME/.opencode/bin/opencode"
printf '%s %s\n' "https://github.com/anomalyco/opencode v$OPENCODE_VERSION $target" "$(sha256sum "$work/opencode.tar.gz" | cut -d' ' -f1)" >> "$BACKUP/upstream-versions.txt"
"$HOME/.opencode/bin/opencode" --version >/dev/null || die 'OpenCode binary does not run.'

marker='# >>> davooojkk-assets dev >>>'
if [[ -L $HOME/.bashrc ]]; then die 'Refusing symlinked .bashrc.'; fi
if ! grep -Fqx "$marker" "$HOME/.bashrc" 2>/dev/null; then
 backup_path .bashrc
 if [[ -s $HOME/.bashrc && $(tail -c 1 "$HOME/.bashrc" | wc -l) == 0 ]]; then printf '\n' >> "$HOME/.bashrc"; fi
 cat >> "$HOME/.bashrc" <<'CFG'
# >>> davooojkk-assets dev >>>
case ":$PATH:" in *":$HOME/.opencode/bin:"*) ;; *) PATH="$HOME/.opencode/bin:$PATH" ;; esac
export PATH
command -v zoxide >/dev/null && eval "$(zoxide init bash)"
command -v direnv >/dev/null && eval "$(direnv hook bash)"
# <<< davooojkk-assets dev <<<
CFG
fi

if command -v uv >/dev/null; then echo 'uv already installed.'
else backup_path .local/bin/uv; pipx install uv || warn 'uv not installed; run pipx install uv later.'; fi

{
 printf 'node %s\n' "$(node -v 2>/dev/null)"
 printf 'npm %s\n' "$(npm -v 2>/dev/null)"
 printf 'code %s\n' "$(code --version 2>/dev/null | head -n 1)"
 printf 'opencode %s\n' "$("$HOME/.opencode/bin/opencode" --version 2>/dev/null | head -n 1)"
 printf 'uv %s\n' "$(uv --version 2>/dev/null)"
} >> "$BACKUP/dev-versions.txt"

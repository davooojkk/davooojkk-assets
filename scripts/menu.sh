# Interactive profile menu: fzf with a numbered textual fallback.
# Scope: exactly two decisions — which profile, and whether to proceed.
# Anything with a sane default (GTK4, auto-menu, low-effects) stays a CLI flag.
# A "force" argument selects the fzf UI even without a TTY on stdin; it is how
# --menu guarantees the menu is really used when the user asks for it. fzf
# itself still cancels cleanly (exit 2) when no terminal exists at all.

# Prints the profile name to stdout; returns 1 if the user cancels.
menu_pick_profile(){
 local pick rc=0 force=${1:-}
 if command -v fzf >/dev/null && [[ -t 0 || $force == force ]]; then
  pick=$(printf '%s\n' \
   'minimal|Minimal: atajos, teclado, escritorio, terminal y btop' \
   'full|Full: añade browser, store, blur, clipboard, tiling y lockscreen' \
   'dev|Dev: minimal más herramientas de desarrollo' \
   | fzf --height=45% --reverse --delimiter='|' --with-nth=2.. \
     --header='DAVOOOJKK ASSETS · BlackPink · ¿qué perfil instalar?' --prompt='perfil > ' \
     --color='fg:#c9c9d1,hl:#FF007F,prompt:#FF007F,pointer:#FF007F,info:#FF007F,border:#FF007F' 2>/dev/null) || rc=$?
  if (( rc == 0 )); then
   [[ $pick == minimal || $pick == full || $pick == dev ]] || return 1
   printf '%s\n' "$pick"; return 0
  elif (( rc == 2 )); then : # fzf cannot start (no terminal); fall through to text
  else return 1; fi
 fi
 echo 'DAVOOOJKK ASSETS · BlackPink' >&2
 echo '  1) minimal  Atajos, teclado, escritorio, terminal y btop' >&2
 echo '  2) full     Añade browser, store, blur, clipboard, tiling y lockscreen' >&2
 echo '  3) dev      Minimal más herramientas de desarrollo' >&2
 printf 'Perfil (1-3) [1]: ' >&2
 read -r pick || pick=1
 case ${pick:-1} in 1) pick=minimal;; 2) pick=full;; 3) pick=dev;; *) return 1;; esac
 printf '%s\n' "$pick"
}

# Summary and go/no-go: states the exact plan and asks once.
menu_confirm_plan(){
 printf 'Se instalará: %s\n' "$*" >&2
 local pick rc=0 force=${1:-}
 if command -v fzf >/dev/null && [[ -t 0 || $force == force ]]; then
  pick=$(printf 'instalar\nsalir\n' | fzf --height=25% --reverse \
    --header='¿Continuar con la instalación?' --prompt='acción > ' \
    --color='hl:#FF007F,prompt:#FF007F,pointer:#FF007F,info:#FF007F,border:#FF007F' 2>/dev/null) || rc=$?
  if (( rc == 2 )); then confirm '¿Continuar con la instalación?'; else [[ $rc == 0 && $pick == instalar ]]; fi
 else
  confirm '¿Continuar con la instalación?'
 fi
}

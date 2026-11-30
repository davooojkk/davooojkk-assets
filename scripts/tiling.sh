install_extension 7065 tilingshell@ferrarodomenico.com || warn 'Tiling Shell unavailable for this GNOME version; native tiling retained.'
# Apply the safe profile immediately (border without "smart" radius) instead of waiting for --finish.
source "$ROOT/scripts/extension-settings.sh"
if dir=$(ext_schema_dir tilingshell@ferrarodomenico.com); then
 configure_tiling "$dir" || warn 'Tiling settings pending; run --finish after relogin.'
else warn 'Tiling schema unavailable yet; run --finish after relogin.'; fi

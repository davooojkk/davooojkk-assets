[[ ${XDG_SESSION_TYPE:-} == wayland ]] || warn 'Native multi-touch requires compatible GNOME session/hardware.'
t=org.gnome.desktop.peripherals.touchpad
set_key "$t" tap-to-click true
set_key "$t" two-finger-scrolling-enabled true
set_key "$t" natural-scroll true
if ((GNOME_MAJOR >= 49)); then install_extension 11652 || warn 'Advanced gesture extension unavailable; native gestures retained.'; else warn 'Advanced extension omitted on this GNOME release.'; fi

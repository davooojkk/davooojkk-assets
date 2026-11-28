#!/usr/bin/env python3
"""Set user GNOME keyboard layouts and switching; never modify system locales."""
REQUIRED = [('xkb', 'latam'), ('xkb', 'br')]


def merge_sources(existing):
    """Keep all user layouts (including IBus), after the two requested XKB layouts."""
    return list(dict.fromkeys(REQUIRED + [tuple(source) for source in existing]))


def main():
    from gi.repository import Gio, GLib
    sources = Gio.Settings.new('org.gnome.desktop.input-sources')
    wm = Gio.Settings.new('org.gnome.desktop.wm.keybindings')
    desired = [
        (sources, 'sources', GLib.Variant('a(ss)', merge_sources(sources.get_value('sources').unpack()))),
        (sources, 'per-window', GLib.Variant('b', False)),
        (wm, 'switch-input-source', GLib.Variant('as', ['<Super>space'])),
        (wm, 'switch-input-source-backward', GLib.Variant('as', ['<Super><Shift>space'])),
    ]
    for settings, key, value in desired:
        if key not in settings.list_keys() or not settings.is_writable(key):
            raise RuntimeError(f'Keyboard setting unavailable or locked: {key}')
    for settings, key, value in desired:
        if not settings.set_value(key, value):
            raise RuntimeError(f'Could not set {key}; see installer backup')
    Gio.Settings.sync()
    for settings, key, value in desired:
        if settings.get_value(key).unpack() != value.unpack():
            raise RuntimeError(f'Keyboard setting verification failed: {key}')
    print('Keyboard sources:', sources.get_value('sources').print_(True))
    print('Switch: Super+Space; reverse: Super+Shift+Space. Existing layouts preserved.')


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""Apply and read back GNOME shortcuts; no root or whole-dconf reset."""
import argparse
import re
import sys

MEDIA = 'org.gnome.settings-daemon.plugins.media-keys'
WM = 'org.gnome.desktop.wm.keybindings'
SHELL = 'org.gnome.shell.keybindings'
MUTTER = 'org.gnome.mutter.keybindings'
CUSTOM = MEDIA + '.custom-keybinding'
BASE = '/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/'
BINDINGS = {
    (MEDIA, 'home'): ['<Super>e'],
    (MEDIA, 'screensaver'): ['<Super>l'],
    (WM, 'show-desktop'): ['<Super>d'],
    (WM, 'panel-run-dialog'): ['<Alt>F2', '<Super>r'],
    (WM, 'maximize'): ['<Super>Up'],
    (WM, 'unmaximize'): ['<Super>Down'],
    (WM, 'switch-applications'): ['<Alt>Tab'],
    (WM, 'switch-applications-backward'): ['<Alt><Shift>Tab'],
    (WM, 'close'): ['<Alt>F4'],
    (MUTTER, 'toggle-tiled-left'): ['<Super>Left'],
    (MUTTER, 'toggle-tiled-right'): ['<Super>Right'],
    (SHELL, 'toggle-overview'): ['<Super>Tab'],
    (SHELL, 'show-screenshot-ui'): ['Print', '<Super><Shift>s'],
}
COMMANDS = {
    'kitty': ('kitty', '<Control><Alt>t'),
    'settings': ('gnome-control-center', '<Super>i'),
    'monitor': ('gnome-system-monitor', '<Control><Shift>Escape'),
}

def normalized(value):
    aliases = {'ctrl': 'control', 'primary': 'control', 'mod4': 'super', 'mod1': 'alt', 'esc': 'escape'}
    mods = [aliases.get(x, x) for x in re.findall(r'<([^>]+)>', value.lower())]
    key = re.sub(r'<[^>]+>', '', value.lower())
    return tuple(sorted(mods)), aliases.get(key, key)

def without_conflicts(values, reserved):
    return [v for v in values if normalized(v) not in reserved]

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true', help='Read-only check')
    args = parser.parse_args()
    from gi.repository import Gio
    source = Gio.SettingsSchemaSource.get_default()
    schemas = {name: Gio.Settings.new(name) for name in (MEDIA, WM, SHELL, MUTTER) if source.lookup(name, True)}
    errors = []
    desired = {}
    for target, values in BINDINGS.items():
        name, key = target
        if name not in schemas or key not in schemas[name].list_keys():
            errors.append(f'Unavailable: {name} {key}'); continue
        # Preserve any extra screenshot bindings already configured.
        if key == 'show-screenshot-ui':
            values = list(dict.fromkeys(values + schemas[name].get_strv(key)))
        desired[target] = values
    reserved = {normalized(v) for values in BINDINGS.values() for v in values}
    reserved.update(normalized(v) for _, v in COMMANDS.values())
    def write(settings, key, values, kind='strv'):
        old = getattr(settings, 'get_'+kind)(key)
        if old == values: return
        if args.check:
            errors.append(f'Mismatch: {key}: {old!r} expected {values!r}'); return
        if not settings.is_writable(key) or not getattr(settings, 'set_'+kind)(key, values):
            errors.append(f'Cannot write: {key}'); return
        Gio.Settings.sync()
        if getattr(settings, 'get_'+kind)(key) != values:
            errors.append(f'Readback failed: {key}')
    # Release only conflicting shortcuts, preserving other accelerators.
    for name, settings in schemas.items():
        for key in settings.list_keys():
            if (name,key) in desired or key == 'custom-keybindings': continue
            value = settings.get_value(key)
            if value.get_type_string() != 'as': continue
            old = value.unpack()
            new = without_conflicts(old, reserved)
            if new != old:
                print(f'Conflict: {name} {key}: {old!r} -> {new!r}')
                write(settings, key, new)
    for (name,key), values in desired.items():
        write(schemas[name], key, values)
    media = schemas.get(MEDIA)
    if media is None or 'custom-keybindings' not in media.list_keys() or not source.lookup(CUSTOM, True):
        errors.append('Custom shortcut schema missing')
    else:
        paths = media.get_strv('custom-keybindings')
        own = {BASE+'davooojkk-'+name+'/' for name in COMMANDS}
        for path in paths:
            if path in own: continue
            prev = Gio.Settings.new_with_path(CUSTOM, path)
            if normalized(prev.get_string('binding')) in reserved:
                print('Conflict: disabling previous binding:', prev.get_string('name'))
                write(prev, 'binding', '', 'string')
        for name, (command, key) in COMMANDS.items():
            path = BASE+'davooojkk-'+name+'/'
            custom = Gio.Settings.new_with_path(CUSTOM, path)
            write(custom, 'name', 'davooojkk assets: '+name, 'string')
            write(custom, 'command', command, 'string')
            write(custom, 'binding', key, 'string')
            if path not in paths: paths.append(path)
        write(media, 'custom-keybindings', paths)
    Gio.Settings.sync()
    if errors:
        for error in errors: print('ERROR:', error, file=sys.stderr)
        return 1
    print('GNOME shortcut settings verified. Test actual key presses in the desktop session.')
    return 0

if __name__ == '__main__':
    sys.exit(main())

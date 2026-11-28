from gi.repository import Gio

def bind(schema,key,values):
    s=Gio.Settings.new(schema)
    if key in s.list_keys():
        if not s.set_strv(key,values): print('Unable:',schema,key)
    else: print('Unavailable:',schema,key)

media='org.gnome.settings-daemon.plugins.media-keys'
wm='org.gnome.desktop.wm.keybindings'
shell='org.gnome.shell.keybindings'
mutter='org.gnome.mutter.keybindings'
for schema,key,values in [
(media,'terminal',[]),(media,'home',['<Super>e']),(media,'screensaver',['<Super>l']),
(wm,'show-desktop',['<Super>d']),(wm,'panel-run-dialog',['<Alt>F2','<Super>r']),
(wm,'maximize',['<Super>Up']),(wm,'unmaximize',['<Super>Down']),
(wm,'switch-applications',['<Alt>Tab']),(wm,'close',['<Alt>F4']),
(mutter,'toggle-tiled-left',['<Super>Left']),(mutter,'toggle-tiled-right',['<Super>Right']),
(wm,'switch-applications-backward',['<Alt><Shift>Tab']),
(shell,'toggle-overview',['<Super>Tab'])]: bind(schema,key,values)
s=Gio.Settings.new(shell)
if 'show-screenshot-ui' in s.list_keys():
    bind(shell,'show-screenshot-ui',list(dict.fromkeys(s.get_strv('show-screenshot-ui')+['Print','<Super><Shift>s'])))
m=Gio.Settings.new(media); paths=m.get_strv('custom-keybindings')
for name,command,key in [('kitty','kitty','<Control><Alt>t'),('settings','gnome-control-center','<Super>i'),('monitor','gnome-system-monitor','<Control><Shift>Escape')]:
    path=f'/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/davooojkk-{name}/'
    custom=Gio.Settings.new_with_path(media+'.custom-keybinding',path)
    custom.set_string('name','davooojkk assets: '+name); custom.set_string('command',command); custom.set_string('binding',key)
    # Reuse the new binding and remove only a duplicate with the same command/key.
    for existing in list(paths):
        if existing == path: continue
        prev=Gio.Settings.new_with_path(media+'.custom-keybinding',existing)
        if prev.get_string('binding') == key:
            if prev.get_string('command') == command: paths.remove(existing)
            else: print('Potential shortcut conflict:', key, prev.get_string('name'))
    if path not in paths: paths.append(path)
m.set_strv('custom-keybindings',paths); Gio.Settings.sync()

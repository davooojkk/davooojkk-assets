import json, re, stat, sys, zipfile
from pathlib import PurePosixPath

def validate(path, major, expected=''):
    with zipfile.ZipFile(path) as z:
        seen=set(); total=0
        for f in z.infolist():
            p=PurePosixPath(f.filename)
            if p.is_absolute() or '..' in p.parts or '\\' in f.filename or not p.parts or str(p) in seen:
                raise ValueError('Unsafe or duplicated ZIP path')
            if stat.S_ISLNK(f.external_attr >> 16): raise ValueError('ZIP symlink refused')
            seen.add(str(p)); total+=f.file_size
            if total>128*1024*1024: raise ValueError('ZIP too large')
        m=json.loads(z.read('metadata.json'))
        uuid=m['uuid']
        if not re.fullmatch(r'[A-Za-z0-9_@+.-]+', uuid) or uuid in ('.','..') or (expected and uuid!=expected): raise ValueError('Invalid/unexpected UUID')
        if major not in [str(v).split('.')[0] for v in m['shell-version']]: raise ValueError('Incompatible GNOME')
        return uuid
if __name__=='__main__': print(validate(*sys.argv[1:]))

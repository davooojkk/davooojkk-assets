import sys, tarfile
# Python 3.12+ (Ubuntu 24.04 and later). data filter blocks escapes and special files.
with tarfile.open(sys.argv[1], 'r:gz') as t:
    members=t.getmembers()
    if sum(m.size for m in members)>256*1024*1024: raise ValueError('Cursor archive too large')
    t.extractall(sys.argv[2], members=members, filter='data')

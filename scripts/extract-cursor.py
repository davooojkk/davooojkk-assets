import os, sys, tarfile
# Python 3.12+ (Ubuntu 24.04 and later). data filter blocks escapes and special files.
LIMIT = 2 * 1024**3
with tarfile.open(sys.argv[1], 'r:gz') as t:
    members = t.getmembers()
    total = sum(m.size for m in members)
    if total > LIMIT:
        raise ValueError('Archive too large')
    compressed = os.path.getsize(sys.argv[1]) or 1
    if total > 128 * 1024**2 and total / compressed > 200:
        raise ValueError('Suspicious compression ratio')
    t.extractall(sys.argv[2], members=members, filter='data')

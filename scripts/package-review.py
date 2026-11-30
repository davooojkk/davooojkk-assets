#!/usr/bin/env python3
"""Read-only comparison: packages installed during one run are not necessarily safe to remove."""
import argparse
from pathlib import Path

def installed(path):
    result={}
    for line in path.read_text().splitlines():
        name,version,status=line.split('\t',2)
        if status=='install ok installed':result[name]=version
    return result

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('backup',type=Path);a=p.parse_args()
    before=installed(a.backup/'packages-before.tsv');after=installed(a.backup/'packages-after.tsv')
    manual=set((a.backup/'apt-manual-after.txt').read_text().splitlines())
    print('New installed packages (not a removal list):')
    for name in sorted(after.keys()-before.keys()):print(f'{name}\t{after[name]}\t{"manual" if name in manual or name.split(":")[0] in manual else "auto/unknown"}')
    print('Version changes:')
    for name in sorted(before.keys()&after.keys()):
        if before[name]!=after[name]:print(f'{name}\t{before[name]} -> {after[name]}')
    print('Packages no longer installed:')
    for name in sorted(before.keys()-after.keys()):print(name)
    print('Review dependencies with apt-get -s remove PACKAGE. Do not pipe this output into APT.')
if __name__=='__main__':main()

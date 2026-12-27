# mkcpio.py DIR OUT [raw]: make a newc cpio of DIR, compressed with lzma
# unless raw is given.
# Runs with the python 2.7 of QTS as well as python 3; the cpio of QTS
# (busybox) can not create archives.
import os
import subprocess
import sys


def entry(name, data, mode, ino):
    name = name.encode('ascii') + b'\0'
    f = (ino, mode, 0, 0, 1, 0, len(data), 0, 0, 0, 0, len(name), 0)
    h = ('070701' + ''.join('%08X' % v for v in f)).encode('ascii') + name
    h += b'\0' * (-len(h) % 4)
    return h + data + b'\0' * (-len(data) % 4)


def main():
    top, out = sys.argv[1:3]
    buf = []
    ino = 1000
    for root, dirs, files in os.walk(top):
        dirs.sort()
        rel = os.path.relpath(root, top)
        if rel != '.':
            buf.append(entry(rel, b'', 0o040755, ino))
            ino += 1
        for n in sorted(files):
            p = os.path.join(root, n)
            with open(p, 'rb') as f:
                data = f.read()
            mode = 0o100755 if os.access(p, os.X_OK) else 0o100644
            buf.append(entry(os.path.relpath(p, top), data, mode, ino))
            ino += 1
    buf.append(entry('TRAILER!!!', b'', 0, 0))
    if sys.argv[3:] == ['raw']:
        with open(out, 'wb') as f:
            f.write(b''.join(buf))
        return
    with open(out, 'wb') as f:
        p = subprocess.Popen(['lzma', '-9', '-c'], stdin=subprocess.PIPE,
                             stdout=f)
        p.communicate(b''.join(buf))
    if p.returncode != 0:
        sys.exit('lzma failed')


main()

# mkovl.py SRC_B SRC_D EXTRA OUT : B 世代の機種設定と CPU 名を initrd に重ねる cpio を作る
# SRC_B は QTS 5.2.11 (TS-X53B)、SRC_D は QTS 6.1 (TS-X53D) の initrd を開いた所。initrd.boot の後ろに
# EXTRA_DIR の下のファイルを足したもの (etc/init.d/ の下は 0755、ほかは 0644)。
import lzma, sys, os, glob, time
src_b, src_h, extra, out = sys.argv[1:5]
files = []
for p in sorted(glob.glob(os.path.join(src_b, 'etc', 'model_QY47*.conf'))):
    files.append(('etc/' + os.path.basename(p), open(p, 'rb').read(), 0o100644))
pc = open(os.path.join(src_h, 'etc', 'platform.conf'), 'rb').read()
assert pc.count(b'Platform = X86_GEMINILAKE') == 1
files.append(('etc/platform.conf', pc.replace(b'Platform = X86_GEMINILAKE', b'Platform = X86_APOLLOLAKE'), 0o100644))
for root, _, names in os.walk(extra):
    for n in sorted(names):
        p = os.path.join(root, n)
        r = os.path.relpath(p, extra)
        files.append((r, open(p, 'rb').read(), 0o100755 if r.startswith('etc/init.d/') else 0o100644))
def ent(name, data, mode, ino):
    nb = name.encode() + b'\0'
    h = b'070701' + b''.join(b'%08X' % v for v in
        (ino, mode, 0, 0, 1, int(time.time()), len(data), 0, 0, 0, 0, len(nb), 0))
    r = h + nb
    r += b'\0' * ((4 - len(r) % 4) % 4)
    r += data
    r += b'\0' * ((4 - len(r) % 4) % 4)
    return r
c = b''
for i, (n, d, m) in enumerate(files):
    c += ent(n, d, m, 1000 + i)
c += ent('TRAILER!!!', b'', 0, 0)
z = lzma.compress(c, format=lzma.FORMAT_ALONE)
open(out, 'wb').write(z)
print('\n'.join(n for n, _, _ in files), len(c), len(z))

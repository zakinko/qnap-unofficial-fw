#!/bin/sh
# assemble.sh IMG OVL.lzma WORK : 公式の TS-X53D の img から、p3 に書く file を WORK/hb に作る (NAS の上で)
set -e
I=$1; O=$2; W=$3; mkdir -p "$W/x"
/sbin/PC1 d QNAPNASVERSION5 "$I" "$W/o.tgz" "$W/o.sig"
tar xzf "$W/o.tgz" -C "$W/x"
rm -rf "$W/hb"; mkdir "$W/hb"
for f in bzImage initrd.boot rootfs2.bz rootfs_ext.tgz qpkg.tar; do cp "$W/x/$f"* "$W/hb/"; done
B=$(cut -d' ' -f3 "$W/x/initrd.boot.cksum")
H=$W/hb/initrd.boot; n=$(stat -c %s "$H"); p=$(( (4 - n % 4) % 4 ))
[ $p -gt 0 ] && dd if=/dev/zero bs=1 count=$p 2>/dev/null >> "$H"
cat "$O" >> "$H"
set -- $(/sbin/cksum "$H"); echo "$1 $2 $B" > "$H.cksum"
ls "$W/hb"; du -sk "$W/hb"

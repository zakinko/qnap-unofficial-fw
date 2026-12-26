# write-p2.sh P2DEV P3DEV : 動いた p3 の boot/ を p2 に写す (ラベルは触らない)
set -e
P2=$1; P3=$2; M=/dev/shm/c-d4f5; mkdir -p $M/a $M/b
mount $P2 $M/a; mount -o ro $P3 $M/b
[ -d $M/a/boot ] && [ -s $M/b/boot/bzImage ]
rm -f $M/a/boot/*; cp -p $M/b/boot/* $M/a/boot/ || echo "COPY FAILED"
sync; umount $M/a; echo 3 > /proc/sys/vm/drop_caches; mount -o ro $P2 $M/a
(cd $M/b/boot && md5sum *) > $M/p3.md5; (cd $M/a/boot && md5sum -c $M/p3.md5) | grep -c OK; (cd $M/a/boot && md5sum -c $M/p3.md5 2>/dev/null) | grep -v OK || true
wc -l < $M/p3.md5; df -k $M/a | tail -1; umount $M/a $M/b

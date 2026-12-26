# write-p3.sh P1 P3 DIR : p3 に DIR の file を書き、次の起動を p3 にする。img の写しで試すときは LO="-o loop"
set -e
P1=$1; P3=$2; HB=$3; M=/dev/shm/c-d4f5; mkdir -p $M/a $M/b
mount $LO $P3 $M/b
[ -d $M/b/boot ] || { umount $M/b; exit 1; }
rm -f $M/b/boot/*
cp $HB/* $M/b/boot/ || { echo "COPY FAILED"; df -k $M/b; umount $M/b; exit 1; }
sync; df -k $M/b | tail -1; umount $M/b; echo 3 > /proc/sys/vm/drop_caches
mount -o ro${LO:+,loop} $P3 $M/b; bad=0
for f in bzImage initrd.boot qpkg.tar rootfs2.bz rootfs_ext.tgz; do
 [ "$(/sbin/cksum $M/b/boot/$f | cut -d' ' -f1,2)" = "$(cut -d' ' -f1,2 $M/b/boot/$f.cksum)" ] && echo "$f ok" || { echo "$f BAD"; bad=1; }
done
umount $M/b; [ $bad = 0 ]
mount $LO -t vfat $P1 $M/a
sed 's/^saved_entry=0$/saved_entry=1/' $M/a/grubenv > $M/g.new
[ "$(stat -c %s $M/a/grubenv)" = "$(stat -c %s $M/g.new)" ] && grep -q '^saved_entry=1$' $M/g.new && cp $M/g.new $M/a/grubenv
grep -a saved_entry $M/a/grubenv; sync; umount $M/a; echo WROTE

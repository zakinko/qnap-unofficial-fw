#!/bin/sh
# sync.sh [restore]
# Without argument, some minutes after a boot: the new firmware works, so put
# it in the other slot too.  GRUB starts the two slots in turn; with different
# firmware in them the NAS would change its version at every boot.  What was
# in the other slot is kept in data/previous.
# restore: write data/previous to the slot that starts next.
HERE=$(cd "$(dirname "$0")" && pwd)
DATA=${UFW_DATA:-$HERE/data}
RUN=/var/run/unofficial-fw
C=/mnt/ufw_cur.$$
N=/mnt/ufw_next.$$

die()
{
	umount "$C" 2>/dev/null; rmdir "$C" 2>/dev/null
	umount "$N" 2>/dev/null; rmdir "$N" 2>/dev/null
	echo "sync.sh: $*" >&2
	exit 1
}

. "$HERE/ufw_lib.sh"
if [ "$1" = restore ]; then
	ufw_find_slots || die "boot slots not found"
	ufw_check_files "$DATA/previous" || die "nothing to go back to"
	: > $RUN.pending
	ufw_write_slot "$DATA/previous" "$NEXT_DEV" "$N" || die "cannot write $NEXT_DEV"
	echo "restored, starts at the next boot"
	exit 0
fi

[ -s /etc/unofficial-fw.build ] || exit 0	# an official firmware is running
mkdir $RUN.synced 2>/dev/null || exit 0		# once per boot
[ -e $RUN.pending ] && exit 0			# an update waits for the reboot
ufw_find_slots || die "boot slots not found"
mkdir -p "$C" "$N"
mount -o ro "$CUR_DEV" "$C" || die "mount $CUR_DEV"
mount -o ro "$NEXT_DEV" "$N" || die "mount $NEXT_DEV"
ufw_check_files "$C/boot" || die "$CUR_DEV is damaged"
if cmp -s "$C/boot/initrd.boot" "$N/boot/initrd.boot" && ufw_check_files "$N/boot"; then
	umount "$C"; umount "$N"; rmdir "$C" "$N"
	exit 0
fi
if ufw_check_files "$N/boot"; then
	rm -rf "$DATA/previous.new"; mkdir -p "$DATA/previous.new"
	cp "$N"/boot/* "$DATA/previous.new/" && ufw_check_files "$DATA/previous.new" ||
	    die "cannot keep the old firmware"
	rm -rf "$DATA/previous"; mv "$DATA/previous.new" "$DATA/previous"
fi
umount "$N"
[ -e $RUN.pending ] && die "an update came in between"
ufw_write_slot "$C/boot" "$NEXT_DEV" "$N" || die "cannot write $NEXT_DEV"
umount "$C"; rmdir "$C"
echo "copied $CUR_DEV to $NEXT_DEV"

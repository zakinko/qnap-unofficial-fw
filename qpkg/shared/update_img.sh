#!/bin/sh
# Installed in the image as update_img.sh; update.sh of QTS runs it with the
# unpacked image in place.  It writes only the boot slot that is not running,
# which is also the one GRUB starts next.  If the new firmware does not come
# up, a power cycle starts the old one.
eval "$(grep -E '^(UPDATE_FOLDER|UPDATE_PROCESS|UPDATE_FW_PROCESS|SYS_UPDATE_PROGRESS|LIVE_UPDATE_DO_REBOOT)=' /etc/init.d/update.sh)"
SRC=${UPDATE_FOLDER:-/mnt/HDA_ROOT/update}
MNT=/mnt/ufw_slot.$$

progress()
{
	for i in "$UPDATE_PROCESS" "$UPDATE_FW_PROCESS" "$SYS_UPDATE_PROGRESS"; do
		[ -n "$i" ] && echo "$1" > "$i"
	done
}

die()
{
	echo "unofficial-fw: $*" >&2
	umount "$MNT" 2>/dev/null
	rmdir "$MNT" 2>/dev/null
	progress -6
	exit 1
}

. "$SRC/ufw_lib.sh" || die "no ufw_lib.sh"
progress 1
ufw_find_slots || die "boot slots not found"
ufw_check_files "$SRC" || die "damaged image"
progress 2
: > /var/run/unofficial-fw.pending
ufw_write_slot "$SRC" "$NEXT_DEV" "$MNT" || die "cannot write $NEXT_DEV"
progress 3
[ -n "$LIVE_UPDATE_DO_REBOOT" ] && : > "$LIVE_UPDATE_DO_REBOOT"
[ -x /sbin/lock_system_update ] && /sbin/lock_system_update unlock
exit 0

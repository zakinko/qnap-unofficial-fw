# Boot slot handling, shared by update_img.sh and unofficial-fw.sh.
# The boot disk has three partitions of interest: p1 (vfat) with GRUB and its
# grubenv, p2 and p3 (ext2) with a copy of the firmware each.  At every boot
# grub.cfg starts the entry saved_entry (0 = p2, 1 = p3) and flips it, so on a
# running system saved_entry names the slot that is not running.
UFW_FILES="bzImage initrd.boot rootfs2.bz rootfs_ext.tgz qpkg.tar"

# Print the ext2 label of $1 (superblock at 1024, s_volume_name at 0x78).
ufw_label()
{
	dd if="$1" bs=1 skip=1144 count=16 2>/dev/null | tr -d '\000'
}

# Set P1_DEV, NEXT_DEV (not running) and CUR_DEV (running).
ufw_find_slots()
{
	local d p m n

	P1_DEV=; NEXT_DEV=; CUR_DEV=
	for d in /dev/mmcblk[0-9] /dev/sd[a-z] /dev/sd[a-z][a-z]; do
		[ -b "$d" ] || continue
		case $d in *[0-9]) p=${d}p ;; *) p=$d ;; esac
		[ -b "${p}2" ] && [ -b "${p}3" ] || continue
		[ "$(ufw_label "${p}2")" = QTS_BOOT_PART2 ] || continue
		[ "$(ufw_label "${p}3")" = QTS_BOOT_PART3 ] || continue
		P1_DEV=${p}1
		break
	done
	[ -n "$P1_DEV" ] || return 1
	m=/mnt/ufw_p1.$$
	mkdir -p "$m" && mount -t vfat -o ro "$P1_DEV" "$m" || return 1
	n=$(sed -n 's/^saved_entry=\([01]\)$/\1/p' "$m/grubenv")
	umount "$m"; rmdir "$m"
	case $n in
	0) NEXT_DEV=${p}2; CUR_DEV=${p}3 ;;
	1) NEXT_DEV=${p}3; CUR_DEV=${p}2 ;;
	*) return 1 ;;
	esac
}

# Check the files in $1 against their .cksum.
ufw_check_files()
{
	local f

	for f in $UFW_FILES; do
		[ -s "$1/$f" ] && [ -s "$1/$f.cksum" ] || return 1
		[ "$(/sbin/cksum "$1/$f" | cut -d' ' -f1,2)" = \
		    "$(cut -d' ' -f1,2 "$1/$f.cksum")" ] || return 1
	done
}

# Replace the firmware in slot $2 with the files in $1, using mount point $3.
ufw_write_slot()
{
	local f need size

	need=$(for f in $UFW_FILES; do ls -l "$1/$f" "$1/$f."*; done |
	    awk '{s += int($5 / 1024) + 5} END {print s + 1024}')
	mkdir -p "$3" && mount "$2" "$3" || return 1
	[ -d "$3/boot" ] || return 1
	size=$(df -k "$3" | awk 'END {print $(NF - 4)}')
	if [ "$need" -gt "$size" ]; then
		echo "unofficial-fw: needs $need KB, the slot has $size KB" >&2
		return 1
	fi
	rm -f "$3"/boot/*
	for f in $UFW_FILES; do
		cp "$1/$f" "$1/$f."* "$3/boot/" || return 1
	done
	sync
	umount "$3" || return 1
	echo 3 > /proc/sys/vm/drop_caches
	mount -o ro "$2" "$3" || return 1
	ufw_check_files "$3/boot" || return 1
	umount "$3"; rmdir "$3"
}

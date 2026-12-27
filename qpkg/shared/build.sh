#!/bin/sh
# build.sh OFFICIAL.zip WORK OUT.img
# Make an update image for the B generation (TS-x53B, TS-x53Be) out of the
# official one of a later generation.  Runs on the NAS.  Nothing in the result
# is meant to be passed on: it contains the files of QNAP.
#
# From the release, checked by ufw.py:
#   UFW_BASE_MODEL, UFW_MODEL		model of the official image, and ours
#   UFW_BASE_PLATFORM, UFW_PLATFORM	the same for platform.conf
#   UFW_DROP				files of qpkg.tar to leave out for space
#
# What the B generation has and the D generation does not was found by
# comparing the two official images of the same version, QTS 5.2.11.3683:
# the board files (model_*, hal_util_*), the i915 firmware and the pictures.
set -e
ZIP=$1; W=$2; OUT=$3
HERE=$(cd "$(dirname "$0")" && pwd)
DATA=${UFW_DATA:-$HERE/data}		# firmware, board files, key
PY=/mnt/ext/opt/Python/bin/python
BM=${UFW_BASE_MODEL:-TS-X53D}
M=${UFW_MODEL:-TS-X53B}
BP=${UFW_BASE_PLATFORM:-X86_GEMINILAKE}
P=${UFW_PLATFORM:-X86_APOLLOLAKE}
MARK=QNAP_FW_UPDATE_IMAGE_DIGITAL_SIGNATURE

die() { echo "build.sh: $*" >&2; exit 1; }
sum() { set -- "$1" "$2" $(/sbin/cksum "$1"); echo "$3 $4 $2" > "$1.cksum"; }
sign() {
	openssl cms -sign -binary -md sha256 -in "$1" -signer "$DATA/key/cert.pem" \
	    -inkey "$DATA/key/key.pem" -outform PEM -out "$2"
}
one() { [ "$(grep -cxF "$2" "$1")" = 1 ] || die "$1 changed, not patching: $2"; }

[ -s "$DATA/key/key.pem" ] || die "no key"
[ -s "$DATA/board/etc/model_QY472_QY580_15_11.conf" ] || die "no board files"
rm -rf "$W"; mkdir -p "$W/x" "$W/i" "$W/o/etc/init.d" "$W/o/etc/default_config" "$W/o/etc/config"
unzip -oq "$ZIP" -d "$W"
IMG=$(ls "$W"/*.img)
[ "$(tail -c 74 "$IMG" | head -c 6)" = icpnas ] || die "unknown trailer"
/sbin/PC1 d QNAPNASVERSION5 "$IMG" "$W/o.tgz" "$W/o.sig" > /dev/null
# the image must be the one QNAP signed
[ "$(/etc/init.d/cs_fw_verify.sh verify_file "$W/o.tgz" "$W/o.sig")" = 0:0 ] ||
	die "the signature of QNAP does not match"
tar xzf "$W/o.tgz" -C "$W/x"
rm -f "$W/o.tgz" "$W/o.sig"

# overlay for the initrd
(cd "$W/i" && lzma -dc "$W/x/initrd.boot" 2>/dev/null | cpio -idm 2>/dev/null) || :
for f in etc/platform.conf etc/init.d/cs_fw_verify.sh etc/default_config/uLinux.conf \
    etc/config/uLinux.conf etc/default_config/Model_Name.conf etc/config/Model_Name.conf; do
	[ -f "$W/i/$f" ] || die "no $f in the initrd"
	cp "$W/i/$f" "$W/o/$f"
done
cp -r "$DATA/board/." "$W/o/"
one "$W/o/etc/platform.conf" "Platform = $BP"
sed -i "s/^Platform = $BP\$/Platform = $P/" "$W/o/etc/platform.conf"
for d in default_config config; do
	one "$W/o/etc/$d/uLinux.conf" "Model = $BM"
	sed -i -e "s/^Model = $BM\$/Model = $M/" \
	    -e "s/^Model Name = $BM\$/Model Name = $M/" "$W/o/etc/$d/uLinux.conf"
	one "$W/o/etc/$d/Model_Name.conf" "$BM"
	echo "$M" > "$W/o/etc/$d/Model_Name.conf"
done
V=etc/init.d/cs_fw_verify.sh
sh "$HERE/patch_verify.sh" "$W/i/$V" "$W/o/$V"
cp "$DATA/key/cert.pem" "$W/o/etc/unofficial-fw.pem"
{ echo "version=${UFW_RELEASE:-$(cat "$HERE/VERSION")}"; echo "base=$(basename "$IMG")"; } > "$W/o/etc/unofficial-fw.build"
# The kernels made for later models have no GPIO driver for Apollo Lake, so
# x53S_pins.ko cannot release the speaker mute.  An app starts too late for the
# voice at the end of the boot (S98).
if [ "$P" = X86_APOLLOLAKE ]; then
	mkdir -p "$W/o/etc/rcS.d" "$W/o/sbin"
	cp "$HERE/speaker-unmute" "$W/o/sbin/"
	cat > "$W/o/etc/rcS.d/S52speaker" <<-'X'
	#!/bin/sh
	[ "$1" = start ] || exit 0
	[ -e /sys/bus/platform/devices/INT3452:00/driver ] || /sbin/speaker-unmute on
	X
	chmod 755 "$W/o/sbin/speaker-unmute" "$W/o/etc/rcS.d/S52speaker"
fi
"$PY" "$HERE/mkcpio.py" "$W/o" "$W/ovl.lzma"
rm -rf "$W/i"

# put it together; the tools that rewrite the firmware of other chips stay out
mkdir "$W/n"
for f in bzImage initrd.boot rootfs2.bz rootfs_ext.tgz qpkg.tar; do mv "$W/x/$f"* "$W/n/"; done
cp "$W/x/fw_info" "$W/x/fw_info.conf" "$W/x/IS_64BITS" "$W/x/IS_STORAGE_V2" "$W/n/"
B=$(cut -d' ' -f3 "$W/n/initrd.boot.cksum")
n=$(stat -c %s "$W/n/initrd.boot"); p=$(((4 - n % 4) % 4))
[ $p = 0 ] || dd if=/dev/zero bs=1 count=$p 2>/dev/null >> "$W/n/initrd.boot"
cat "$W/ovl.lzma" >> "$W/n/initrd.boot"
# The kernel looks for microcode at the very start, in an uncompressed cpio.
if ls "$DATA"/ucode/kernel/x86/microcode/*.bin > /dev/null 2>&1; then
	"$PY" "$HERE/mkcpio.py" "$DATA/ucode" "$W/ucode.cpio" raw
	cat "$W/n/initrd.boot" >> "$W/ucode.cpio"
	mv "$W/ucode.cpio" "$W/n/initrd.boot"
fi
sum "$W/n/initrd.boot" "$B"
sign "$W/n/initrd.boot" "$W/n/initrd.boot.sign"
if [ -n "$UFW_DROP" ]; then
	B=$(cut -d' ' -f3 "$W/n/qpkg.tar.cksum")
	mkdir "$W/q"; tar xf "$W/n/qpkg.tar" -C "$W/q"
	for f in $UFW_DROP; do rm -f "$W/q/$f" "$W/q/$f.sign"; done
	(cd "$W/q" && tar cf ../n/qpkg.tar *)
	rm -rf "$W/q"
	sum "$W/n/qpkg.tar" "$B"
	sign "$W/n/qpkg.tar" "$W/n/qpkg.tar.sign"
fi
cp "$HERE/update_img.sh" "$HERE/ufw_lib.sh" "$W/n/"
chmod 755 "$W/n/update_img.sh"
rm -rf "$W/x"
(cd "$W/n" && tar czf ../n.tgz *)
sign "$W/n.tgz" "$W/n.sig"
/sbin/PC1 e QNAPNASVERSION5 "$W/n.tgz" "$W/n.body" > /dev/null
tail -c 74 "$IMG" | sed "s/$BM/$M/" > "$W/n.tail"
[ "$(stat -c %s "$W/n.tail")" = 74 ] || die "trailer"
{ cat "$W/n.body"; printf %s $MARK; cat "$W/n.sig" "$W/n.tail"; } > "$OUT"
rm -f "$W/n.body" "$IMG"
# read it back the way update.sh does
/sbin/PC1 d QNAPNASVERSION4 "$OUT" "$W/c.tgz" "$W/c.sig" > /dev/null
cmp "$W/c.tgz" "$W/n.tgz" && cmp "$W/c.sig" "$W/n.sig" || die "the image does not read back"
rm -f "$W/c.tgz" "$W/c.sig" "$W/n.tgz"
echo "made $OUT"

#!/bin/sh
# collect.sh [ROOT]
# Gather what build.sh adds, once per NAS: the board files of the B generation
# from the running system (or an unpacked official TS-X53B firmware in ROOT),
# the i915 firmware from kernel.org, the microcode of its CPU from Intel or
# linux-firmware, and a signing key that never leaves here.
set -e
R=${1:-}
HERE=$(cd "$(dirname "$0")" && pwd)
D=${UFW_DATA:-$HERE/data}
FW=https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/i915

umask 077
mkdir -p "$D/key" "$D/board/etc" "$D/board/lib/firmware/i915" "$D/board/home/httpd/v3_menu/layout"
if [ ! -s "$D/key/key.pem" ]; then
	openssl req -x509 -newkey rsa:3072 -nodes -sha256 -days 7300 \
	    -subj "/CN=unofficial-fw local key" -config "$HERE/req.cnf" \
	    -keyout "$D/key/key.pem" -out "$D/key/cert.pem" 2>/dev/null
fi

n=0
for f in "$R"/etc/model_Q[YZ]*.conf "$R"/etc/hal_util_Q[YZ]*.conf; do
	[ -s "$f" ] || continue
	case ${f##*/} in
	*_QY47*|*_QY600*|*_QY670*|*_QY820*|*_QZ060*) ;;
	*) continue ;;
	esac
	[ "$(stat -c %s "$f")" -gt 200 ] || continue	# a stub QTS made itself
	cp "$f" "$D/board/etc/"
	n=$((n + 1))
done
# QuTS hero and an image without them have none; what was kept will do
[ $n -ge 14 ] || n=$(ls "$D/board/etc" | wc -l)
[ $n -ge 14 ] || { echo "collect.sh: only $n board files; run this on QTS 5.2 for the TS-x53B" >&2; exit 1; }
W=${R:+$R/../r}
for f in "$W"/home/httpd/v3_menu/layout/*[Ss][-_][246]53[Bb]*.svg; do
	[ -s "$f" ] && cp "$f" "$D/board/home/httpd/v3_menu/layout/"
done
while read s f; do
	t=$D/board/lib/firmware/i915/$f
	[ -s "$t" ] || curl -sSfL -m 60 -o "$t" "$FW/$f"
	echo "$s  $t" | sha256sum -c - > /dev/null 2>&1 || { rm -f "$t"; echo "collect.sh: bad $f" >&2; exit 1; }
done <<X
b4036e7698130c7a59637e543f6c614495c7076666104a2079d011f0923455f5 bxt_dmc_ver1_07.bin
7be275f5dc7595923fb2f671d72a1a6b2cf9c2c6f703fbf90f6520c273dfd1bf bxt_guc_70.1.1.bin
d68cae0933f5314781e67ac195e5db660fa6350c4030dbee094a724e84d5a9a1 bxt_huc_2.0.0.bin
X
# The microcode of the CPU in this NAS, when the release has one for it.
t=$D/ucode/kernel/x86/microcode/GenuineIntel.bin
case $UFW_UCODE_URL in */amd-ucode/*) t=${t%/*}/AuthenticAMD.bin ;; esac
if [ -n "$UFW_UCODE_URL" ]; then
	[ -e "$t" ] || rm -rf "$D/ucode"	# the disks may come from another NAS
	mkdir -p "${t%/*}"
	s="$UFW_UCODE_SHA256  $t"
	echo "$s" | sha256sum -c - > /dev/null 2>&1 || curl -sSfL -m 60 -o "$t" "$UFW_UCODE_URL"
	echo "$s" | sha256sum -c - > /dev/null 2>&1 || { rm -f "$t"; echo "collect.sh: bad microcode" >&2; exit 1; }
else
	rm -rf "$D/ucode"
fi
find "$D/board" -type d -exec chmod 755 {} \;
find "$D/board" -type f -exec chmod 644 {} \;
echo "collected $n board files"

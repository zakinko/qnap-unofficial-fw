#!/bin/sh
# microcode.sh CURRENT.json
# Compare the microcode in CURRENT.json with what Alpine has: for Intel the
# package intel-ucode, for AMD the linux-firmware that amd-ucode is made from.
# Runs on Alpine; fails when there is something newer, and prints what the
# entry should be.
set -e
J=$(readlink -f "$1")
apk add -q intel-ucode amd-ucode iucode-tool jq
W=$(mktemp -d); cd "$W"
cpio -idm < /boot/intel-ucode.img 2>/dev/null
tag=microcode-$(apk list -I intel-ucode | sed 's/^intel-ucode-\([0-9a-z]*\)-r.*/\1/')
rc=0
for c in $(jq -r '.microcode // {} | keys[]' "$J"); do
	old=$(jq -r --arg c "$c" '.microcode[$c].sha256' "$J")
	case $c in amd-*)
		url=$(jq -r --arg c "$c" '.microcode[$c].url' "$J")
		amd=$(apk list -I amd-ucode | sed 's/^amd-ucode-\([0-9]*\)-r.*/\1/')
		wget -q -O one.bin "${url%=*}=$amd"
		new=$(sha256sum < one.bin | cut -d' ' -f1)
		[ "$new" = "$old" ] && { echo "$c: up to date"; continue; }
		echo "$c: now sha256 $new, from $amd"
		rc=1
		continue ;;
	esac
	# 06-5c-09 is family, model, stepping: signature 0x506c9
	f=$((0x${c%%-*})); s=$((0x${c##*-})); m=${c#*-}; m=$((0x${m%-*}))
	sig=$(printf 0x%x $((m >> 4 << 16 | f << 8 | (m & 15) << 4 | s)))
	[ $f = 6 ] || { echo "$c: family $f is not handled" >&2; exit 2; }
	rm -f one.img; rm -rf one; mkdir one
	iucode_tool -q -s "$sig" --write-earlyfw=one.img kernel/x86/microcode/GenuineIntel.bin
	(cd one && cpio -idm < ../one.img 2>/dev/null)
	new=$(sha256sum < one/kernel/x86/microcode/GenuineIntel.bin | cut -d' ' -f1)
	rev=$(iucode_tool -tb -l one/kernel/x86/microcode/GenuineIntel.bin | sed -n 's/.*rev 0x0*\([0-9a-f]*\),.*/\1/p' | head -1)
	[ "$new" = "$old" ] && { echo "$c: 0x$rev, up to date"; continue; }
	echo "$c: now revision $rev, sha256 $new, from $tag"
	rc=1
done
rm -rf "$W"
exit $rc

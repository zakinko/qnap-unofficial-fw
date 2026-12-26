#!/bin/sh
# patch_verify.sh IN OUT
# Make cs_fw_verify.sh of QTS accept our own certificate besides the one of
# QNAP.  Every check of an image goes through verify_file: the update page,
# update.sh and the check at boot.
# -no-CApath and -no-CAstore: trust that one certificate and nothing else.
if grep -q /etc/unofficial-fw.pem "$1"; then
	[ "$1" = "$2" ] || cp "$1" "$2"
	exit
fi
[ "$(grep -cxF '    local qpkg_name="fw"' "$1")" = 1 ] || {
	echo "patch_verify.sh: $1 changed, not patching" >&2
	exit 1
}
awk '{ print }
$0 == "    local qpkg_name=\"fw\"" {
	print "    if [ -s /etc/unofficial-fw.pem ] && /usr/bin/openssl cms -verify -binary \\"
	print "        -inform PEM -in \"$cs_ds_file\" -content \"$cs_install_file\" \\"
	print "        -CAfile /etc/unofficial-fw.pem -no-CApath -no-CAstore -purpose any \\"
	print "        -out /dev/null >/dev/null 2>&1; then"
	print "        $CMD_ECHO \"0:0\""
	print "        return"
	print "    fi"
}' "$1" > "$2.new.$$" && bash -n "$2.new.$$" && chmod 755 "$2.new.$$" &&
    mv "$2.new.$$" "$2"

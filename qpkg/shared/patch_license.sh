#!/bin/sh
# patch_license.sh
# Remove the QNAP licence-check cron entries that run on hero devices.
# Called by UnofficialFW.sh at QPKG start (after full boot).
#
# On hero, /etc/QTS_ZFS makes qpkg_cli --check_license say "dedicated hero
# device" and pass.  The cron entries are unnecessary, and removing them
# prevents a future firmware update from tightening the check and disabling
# QPKG packages overnight.
#
# Two cron entries:
#   qpkg_cli --check_license 0  — added by init_qpkg.sh, runs daily at 07:50
#   qlicense_tool local_check   — added by LicenseCenter, runs daily at noon
set -e
TAB=/etc/config/crontab

changed=0
for pat in 'check_license' 'qlicense_tool local_check'; do
	if grep -q "$pat" "$TAB"; then
		grep -v "$pat" "$TAB" > "$TAB.lic.$$" &&
		    cat "$TAB.lic.$$" > "$TAB" && rm -f "$TAB.lic.$$"
		changed=1
	fi
done
[ "$changed" = 0 ] || {
	crontab "$TAB"
	echo "$(date '+%F %T') licence cron entries removed"
}

#!/bin/sh
CONF=/etc/config/qpkg.conf
QPKG_NAME=UnofficialFW
ROOT=$(/sbin/getcfg $QPKG_NAME Install_Path -f $CONF)
PY=/mnt/ext/opt/Python/bin/python
LINK=/home/httpd/cgi-bin/qpkg/$QPKG_NAME
TAB=/etc/config/crontab

cron()
{
	# $1: line to have, or nothing; the minute differs from NAS to NAS
	{ grep -v "/$QPKG_NAME/ufw.py auto" $TAB; [ -n "$1" ] && echo "$1"; } > $TAB.ufw &&
	    cat $TAB.ufw > $TAB && rm -f $TAB.ufw
	crontab $TAB
	/etc/init.d/crond.sh restart > /dev/null 2>&1
}

case "$1" in
start)
	[ "$(/sbin/getcfg $QPKG_NAME Enable -u -d FALSE -f $CONF)" = TRUE ] || {
		echo "$QPKG_NAME is disabled."
		exit 1
	}
	mkdir -p "$ROOT/data" && chmod 700 "$ROOT/data"
	mkdir -p /home/httpd/cgi-bin/qpkg
	ln -sfn "$ROOT/ui" $LINK
	M=$(($(cat /sys/class/net/*/address | cksum | cut -d' ' -f1) % 60))
	cron "$M 5 * * * $PY $ROOT/ufw.py auto >> $ROOT/data/log 2>&1"
	if [ -f /etc/unofficial-fw.pem ]; then
		sh "$ROOT/patch_license.sh" >> "$ROOT/data/log" 2>&1
	fi
	(sleep 300; sh "$ROOT/sync.sh" >> "$ROOT/data/log" 2>&1) < /dev/null > /dev/null 2>&1 &
	;;
stop)
	rm -f $LINK
	cron
	;;
restart)
	$0 stop
	$0 start
	;;
*)
	echo "Usage: $0 {start|stop|restart}"
	exit 1
esac
exit 0

#!/bin/sh
# apply.sh IMAGE
# Hand the image to update.sh of QTS.  The running QTS has to know our
# certificate; on the first install from an official one that is put in place
# here, in the RAM disk only, so it is gone at the next boot.
HERE=$(cd "$(dirname "$0")" && pwd)
DATA=${UFW_DATA:-$HERE/data}
V=/etc/init.d/cs_fw_verify.sh

cp "$DATA/key/cert.pem" /etc/unofficial-fw.pem || exit 1
sh "$HERE/patch_verify.sh" $V $V || exit 1
/etc/init.d/update.sh "$1"

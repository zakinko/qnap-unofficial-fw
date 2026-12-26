#!/bin/sh
# imgpatch.sh SRC_update_img.sh DST
# img の中の update_img.sh (update.sh が UPDATE_FOLDER から写して走らせる) に、
# UPDATE_FOLDER に zk_p3_only が在るときは p1 (grub) と p2 (FLASH_RFS1) に触らず、
# p3 (FLASH_RFS2) だけを書き、grubenv の saved_entry を 1 (p3) にする当て物を当てる。
# p2 に残した QTS へ戻れるようにするため。QNAP の img には zk_p3_only が無いので従来どおり。
# 行は h6.0.3.3696 の update_img.sh の img_update() (1032 行から) で、1 回だけ在ることを確かめる。
set -e
S=$1; D=$2
one() { [ "$(grep -cxF "$2" "$1")" = 1 ] || { echo "想定外: $1: $2"; exit 1; }; }
A='	secureboot=$(/sbin/hal_app --check_secure_boot_support)'   # p1 の更新の始まり
B='	echo "Update RFS2..."'                                       # p2 の更新の終わりの次
E='	/bin/umount ${FLASH_RFS2}'                                    # p3 を書き終えた所
one $S "$A"; one $S "$B"; one $S "$E"
A="$A" B="$B" E="$E" awk '
BEGIN { a=ENVIRON["A"]; b=ENVIRON["B"]; e=ENVIRON["E"] }
$0==a { print "\tif [ ! -f ${UPDATE_FOLDER}/zk_p3_only ]; then"; print; next }
$0==b { print "\telse"; print "\t\techo \"zk_p3_only: p1 and p2 left as they are\"";
        print "\tfi"; print; next }
$0==e { print;
        print "\tif [ -f ${UPDATE_FOLDER}/zk_p3_only ] && [ ${FLASH_RFS_ERR} = 0 ]; then";
        print "\t\t# grubenv は固定長。長さを変えずに saved_entry だけを 1 (p3) にする。";
        print "\t\t/bin/mount ${FLASH_BOOT} ${FLASH_BOOT_MP} && {";
        print "\t\t\t_s=$(/bin/stat -c %s ${FLASH_BOOT_MP}/grubenv)";
        print "\t\t\t/bin/sed \"s/^saved_entry=0$/saved_entry=1/\" ${FLASH_BOOT_MP}/grubenv > ${UPDATE_FOLDER}/zk_grubenv.new";
        print "\t\t\t[ \"$(/bin/stat -c %s ${UPDATE_FOLDER}/zk_grubenv.new)\" = \"$_s\" ] && /bin/cp ${UPDATE_FOLDER}/zk_grubenv.new ${FLASH_BOOT_MP}/grubenv";
        print "\t\t\t/bin/rm -f ${UPDATE_FOLDER}/zk_grubenv.new; /bin/sync; /bin/umount ${FLASH_BOOT}";
        print "\t\t}";
        print "\tfi"; next }
{ print }' $S > $D
chmod 755 $D
bash -n $D
diff -u $S $D || true

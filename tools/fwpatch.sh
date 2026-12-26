#!/bin/sh
# fwpatch.sh SRC_INITD DST_DIR
# hero h6.0.3.3696 の initrd の /etc/init.d/update.sh と check_fw_update_cs.sh に、
# 「img の署名が自分の鍵 (/etc/zk_fw_signing.crt、initrd の上書きで入れる) で通れば、
#  QNAP の root CA での検査と degrade_check を飛ばす」当て物を当てる。
# QNAP の img は今までどおり QNAP の root CA で検査される。
# 行は h6.0.3.3696 の initrd.boot から取った物で、元の行が 1 回だけ在ることを確かめてから当てる。
set -e
S=$1; D=$2
mkdir -p "$D"
# PC1 d が ${CS_SIGNATURE} に切り出した署名を、復号した ${_tgz} に対して確かめる。
# 署名は mkimg.sh が `openssl cms -sign -binary -outform PEM` (内容を含まない) で作る。
ZK='[ -s "${CS_SIGNATURE}" ] && [ -f /etc/zk_fw_signing.crt ] && /usr/bin/openssl cms -verify -binary -inform PEM -in "${CS_SIGNATURE}" -content "${_tgz}" -CAfile /etc/zk_fw_signing.crt -purpose any -out /dev/null >/dev/null 2>&1'
one() { [ "$(grep -cxF "$2" "$1")" = 1 ] || { echo "想定外: $1: $2"; exit 1; }; }

# update.sh
#   get_new_ver (PC1 で _tgz と CS_SIGNATURE に分けた直後) の次で自分の鍵を確かめる。
#   if [ -x /sbin/cs_daemon ] ... : QNAP の root CA での検査。ZK_SELF なら飛ばす。
#   /sbin/degrade_check "$path_name" : img の後書きの model と版で弾く。ZK_SELF なら飛ばす。
U=$S/update.sh
L1='	get_new_ver'
L2='	if [ -x /sbin/cs_daemon ] && [ -x /sbin/cs_qdaemon ] && [ -x /etc/init.d/cs_fw_verify.sh ]; then'
L3='	/sbin/degrade_check "$path_name"'
one $U "$L1"; one $U "$L2"; one $U "$L3"
ZK="$ZK" L1="$L1" L2="$L2" L3="$L3" awk '
BEGIN { zk=ENVIRON["ZK"]; l1=ENVIRON["L1"]; l2=ENVIRON["L2"]; l3=ENVIRON["L3"] }
$0==l1 { print; print "\tZK_SELF=0; " zk " && ZK_SELF=1"; next }
$0==l2 { print "\tif [ \"$ZK_SELF\" = 1 ]; then"; print "\t\techo \"$CS_CHECK_PREFIX signed with zk_fw_signing.crt\"";
         sub(/^\tif /, "\telif "); print; next }
$0==l3 { print "\tif [ \"$ZK_SELF\" = 1 ]; then /bin/false; else /sbin/degrade_check \"$path_name\"; fi"; next }
{ print }' $U > $D/update.sh

# check_fw_update_cs.sh (画面の事前検査)
#   sign_size=... の前で、自分の鍵で通れば署名ありと同じ終わり方をする。
C=$S/check_fw_update_cs.sh
M1='	sign_size=$(stat -c%s "${CS_SIGNATURE}" 2>>/dev/null)'
one $C "$M1"
ZK="$ZK" M1="$M1" awk '
BEGIN { zk=ENVIRON["ZK"]; m1=ENVIRON["M1"] }
$0==m1 { print "\tif " zk "; then"; print "\t\t/bin/rm -f \"${_tgz}\"";
         print "\t\t/bin/echo \"0\" > \"${CS_FW_VERIFY_RESULT}\"";
         print "\t\t/bin/echo \"$CS_FW_UPDATE_PREFIX signed with zk_fw_signing.crt, exit by FW_CODE_SIGNING_EXIST\" >> \"$CS_FW_TEST_UPDATE_RESULT\"";
         print "\t\tdo_exit $FW_CODE_SIGNING_EXIST"; print "\tfi" }
{ print }' $C > $D/check_fw_update_cs.sh
chmod 755 $D/update.sh $D/check_fw_update_cs.sh
bash -n $D/update.sh; bash -n $D/check_fw_update_cs.sh
diff -u $U $D/update.sh || true
diff -u $C $D/check_fw_update_cs.sh || true

#!/bin/sh
# mkimg.sh — 当て物入りの QuTS hero の更新用 img を組む。QNAP の箱の上で /sbin/PC1 を使う。
# 署名だけは秘密鍵の在る Mac でする (mksign.sh)。
#
#   sh mkimg.sh body ORIG.img HB_DIR OVL.lzma INITRD_ORIG UPDATE_IMG_SH WORK [TAG]
#       WORK/n.tgz と WORK/n.body (PC1 で暗号化) と WORK/trailer を作る
#   (Mac で) mksign.sh が WORK/n.tgz を読んで WORK/n.sig (PEM の CMS、内容を含まない) を置く
#   sh mkimg.sh pack WORK CERT OUT.img
#       n.body + 目印 + n.sig + trailer を繋いで OUT.img を作り、復号と署名を確かめる
#
# ORIG.img      QNAP 配布の img (例 TS-X53E_20261202-h6.0.3.3696.img)
# HB_DIR        build6.sh が作った hb/ (当て物入りの rootfs2.bz、削った qpkg.tar)
# OVL.lzma      mkovl2.py が作った上書きの cpio (model_QY47*、platform.conf、
#               zk_fw_signing.crt、当て物入りの update.sh と check_fw_update_cs.sh)
# INITRD_ORIG   ORIG.img の中の素の initrd.boot
# UPDATE_IMG_SH imgpatch.sh で当て物をした update_img.sh
#
# img の形 (h6.0.3.3696 の img と sbin/PC1 の文字列で確かめた):
#   PC1 で暗号化した tgz
#   + "QNAP_FW_UPDATE_IMAGE_DIGITAL_SIGNATURE" + 署名 (QNAP のは S/MIME の pkcs7、2503 byte)
#   + 74 byte の後書き: "icpnas" \0\0 \x10\0, model[16], version[16], build date[16], number[16]
#     (etc/init.d/update.sh の get_new_ver は size-48 から version と build を読む)
# PC1 の鍵は update.sh 824 行の `/sbin/PC1 d QNAPNASVERSION4 ...` と同じ。
# PC1 d は目印から後書きの手前までを署名として切り出すだけなので、中身の形は問わない。
set -e
MARK=QNAP_FW_UPDATE_IMAGE_DIGITAL_SIGNATURE
B=/root/daily_build/source/NasX86/Model/TS-X53E/build
case "$1" in
body)
  ORIG=$2; HB=$3; OVL=$4; INI=$5; UIMG=$6; W=$7; TAG=${8:-zk1}
  rm -rf "$W"; mkdir -p "$W/s"
  /sbin/PC1 d QNAPNASVERSION4 "$ORIG" "$W/o.tgz" "$W/o.sig" >/dev/null
  tar xzf "$W/o.tgz" -C "$W/s"
  rm -f "$W/o.tgz" "$W/o.sig"
  # initrd: 素の initrd + 4 byte 境界 + 上書きの cpio
  cp "$INI" "$W/s/initrd.boot"
  n=$(stat -c %s "$W/s/initrd.boot"); p=$(( (4 - n % 4) % 4 ))
  [ $p -gt 0 ] && dd if=/dev/zero bs=1 count=$p 2>/dev/null >> "$W/s/initrd.boot"
  cat "$OVL" >> "$W/s/initrd.boot"
  cp "$HB/rootfs2.bz" "$HB/qpkg.tar" "$W/s/"
  cp "$UIMG" "$W/s/update_img.sh"
  for f in initrd.boot rootfs2.bz qpkg.tar; do
    set -- $(/sbin/cksum "$W/s/$f"); printf '%s %s %s/%s\n' $1 $2 $B $f > "$W/s/$f.cksum"
  done
  # zk_p3_only: 当て物入りの update_img.sh が見て、p1・p2 に触らず p3 だけを書く
  : > "$W/s/zk_p3_only"
  { echo "tag=$TAG"; echo "base=$(basename "$ORIG")"; date -u +built=%Y-%m-%dT%H:%M:%SZ; } > "$W/s/zk_build_info"
  # update.sh は tgz を丸ごと UPDATE_FOLDER に展開するだけなので、並びは問わない
  ( cd "$W/s" && tar czf ../n.tgz $(ls -A) )
  rm -rf "$W/s"
  /sbin/PC1 e QNAPNASVERSION4 "$W/n.tgz" "$W/n.body" >/dev/null
  tail -c 74 "$ORIG" > "$W/trailer"
  [ "$(head -c 6 "$W/trailer")" = icpnas ] || { echo "後書きが想定外"; exit 1; }
  ls -l "$W"
  ;;
pack)
  W=$2; CERT=$3; OUT=$4
  [ -s "$W/n.sig" ] || { echo "n.sig が無い"; exit 1; }
  { cat "$W/n.body"; printf '%s' "$MARK"; cat "$W/n.sig" "$W/trailer"; } > "$OUT"
  # 確かめる: 復号できる、切り出した署名が n.sig と同じ、自分の証明書で検証が通る、中の cksum が合う
  /sbin/PC1 d QNAPNASVERSION4 "$OUT" "$W/c.tgz" "$W/c.sig" | grep -E "model|version|signature"
  cmp "$W/c.tgz" "$W/n.tgz"
  cmp "$W/c.sig" "$W/n.sig"
  /usr/bin/openssl cms -verify -binary -inform PEM -in "$W/c.sig" -content "$W/c.tgz" \
      -CAfile "$CERT" -purpose any -out /dev/null
  mkdir -p "$W/c"
  tar xzf "$W/c.tgz" -C "$W/c" initrd.boot rootfs2.bz qpkg.tar initrd.boot.cksum rootfs2.bz.cksum qpkg.tar.cksum zk_p3_only update_img.sh
  for f in initrd.boot rootfs2.bz qpkg.tar; do
    a=$(/sbin/cksum "$W/c/$f" | cut -d' ' -f1,2); b=$(cut -d' ' -f1,2 "$W/c/$f.cksum")
    [ "$a" = "$b" ] && echo "$f cksum ok" || { echo "$f cksum BAD"; exit 1; }
  done
  grep -c zk_p3_only "$W/c/update_img.sh"
  rm -rf "$W/c" "$W/c.tgz" "$W/c.sig"
  ls -l "$OUT"; /sbin/cksum "$OUT"
  ;;
*) echo "usage: $0 body|pack ..."; exit 1;;
esac

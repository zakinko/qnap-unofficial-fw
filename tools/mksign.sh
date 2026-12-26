#!/bin/sh
# mksign.sh HOST WORK — Mac の上で、QNAP の箱 HOST の WORK/n.tgz に署名して WORK/n.sig を置く。
# 秘密鍵は Mac から出さない。tgz を ssh で流して読み、署名 (PEM の CMS、内容を含まない) だけを送り返す。
# 鍵と証明書: ~/.config/qnap-fw-signing/zk_fw_signing.{key,crt} (2026-12-22 作成、key は 600)
set -e
H=$1; W=$2
K=$HOME/.config/qnap-fw-signing
ssh "$H" "cat '$W/n.tgz'" | openssl cms -sign -binary -md sha256 -in /dev/stdin \
    -signer "$K/zk_fw_signing.crt" -inkey "$K/zk_fw_signing.key" -outform PEM \
  | ssh "$H" "cat > '$W/n.sig'; ls -l '$W/n.sig'"

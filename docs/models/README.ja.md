# QNAP NAS の機種一覧

[English](README.md)

古い機種も含めて、QNAP の NAS の中身をまとめたものです。出荷時の CPU、CPU を
交換できるか、メモリ、最後のファームウェア、BIOS を載せています。全部で 452 機種。
QNAP の公式の文書ではありません。機種ごとの表は英語です。

| Linux のアーキテクチャ | 説明 | 機種の数 |
|---|---|---|
| [x86_64](x86_64.md) | 64-bit Intel and AMD | 332 |
| [x86](x86.md) | 32-bit Intel Atom | 7 |
| [aarch64](aarch64.md) | 64-bit ARM | 32 |
| [armv7](armv7.md) | 32-bit ARM, hard float | 35 |
| [armv5](armv5.md) | older Marvell ARM | 43 |
| [ppc](ppc.md) | 32-bit PowerPC | 2 |

CPU が未確認の機種: TS-100

同じファームウェアを使う兄弟機: [firmware.md](firmware.md)

兄弟機の違い (端子、スロット、表示、大きさなど): [compare.md](compare.md)

ほかの会社の名前で売られた同じ機械 (富士通、エレコム、IODATA、アレクソン、Cisco、Christie): [oem.md](oem.md)

全部を一つの表にしたものが `models.tsv` で、各ページはそこから作っています。

## 表の見方

- **Factory CPU**: 出荷時の CPU。複数の構成があるものは「/」で区切っています。
- **CPU replaceable**: 「soldered」は基板に直付けで、交換できません。
  「Socket」は外せるという意味です。交換は QNAP のサポート外で、BIOS が
  新しい CPU に対応している必要もあります。
- **Factory memory**: 販売された容量と、分かるものはその組み合わせ。
- **Official maximum**: QNAP が示す最大の容量。「reported working」は実際に
  動いたという報告で、ほかのメモリでも動くとは限りません。
- **Firmware**: 2026-12-27 に QNAP のダウンロードページにあった最新のもの。
  「Final」は更新が終わった機種の最終バージョンです。
  その下の名前はファームウェアのファイル名で、同じ名前の機種は同じファイルを使います。
- **BIOS**: QNAP が配っている最新のもの。「none」は配っていないという意味です。
  ファームウェアの更新に新しい BIOS が入っていることもあります。
- **OS updates**: QTS と QuTS hero の更新の状態。QNAP の表記のままで、「Full」、
  「Limited」、または更新が止まった年月とバージョンです。
- **Technical support**: 技術サポートの状態、または終了日。この二つは一致しません。
  サポートが終わっても新しいファームウェアが出ている機種は多く、両方の期日の
  後に修正が出た古い機種もあります。実際に出た日は Firmware の列の日付です。
- **Also sold as**: ほかの会社の名前で売られた同じ機械。確かさは oem.md に書いています。

「?」は未確認です。

## 部品を替える前に

CPU の交換や、公式の最大を超えるメモリの取り付けは自己責任です。保証が
受けられなくなることがあります。バックアップを取り、元の部品を残し、
メモリは検査してから使ってください。

## 自分の NAS を調べる

```sh
grep -m1 'model name' /proc/cpuinfo   # CPU
grep -m1 microcode /proc/cpuinfo      # CPU の microcode
grep MemTotal /proc/meminfo           # メモリ
lspci -nn | grep -i sata              # SATA コントローラ
```

## 出典

2026 年 12 月に読んだ QNAP の製品ページ、ハードウェアマニュアル、製品サポートの
状態、発表資料、ダウンロードページ。QNAP のファームウェアの中身。手元の NAS。
一部の機種の CPU の型番はレビュー記事。「reported」と
あるものは利用者の投稿です。ソケットは CPU の型番から書いています。間違いを
見つけたら、上のコマンドの出力を添えて issue でお知らせください。

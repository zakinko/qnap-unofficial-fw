QTS 6.1.0.3696 (Public Beta 2) for the TS-x53B and TS-x53Be. Tested on a TS-453Be only.

- Loads the newest CPU microcode at boot. The app now looks for it by itself, in the list of [qnap-cpu-microcode](https://github.com/zakinko/qnap-cpu-microcode), and offers to install the firmware again when there is a newer one. On the TS-453Be (Celeron J3455) it goes from 0x2e to 0x48.
- Releases the speaker mute at boot, so the voice alerts can be heard.
- After the restart, enable the app again in App Center. QTS disables apps without a QNAP signature after every firmware update.

To install: download `UnofficialFW.qpkg` below, put it on the NAS with "Install Manually" in App Center, open it and allow beta releases, then press "Check now" and "Install". Make a backup first. The [README](https://github.com/zakinko/qnap-unofficial-fw#installing) has the details.

TS-x53B / TS-x53Be 用の QTS 6.1.0.3696 (Public Beta 2)。試したのは TS-453Be だけです。

- 起動時に CPU の最新の microcode を読み込みます。アプリが [qnap-cpu-microcode](https://github.com/zakinko/qnap-cpu-microcode) の一覧で新しいものを自分で探し、あればファームウェアをもう一度インストールできるようにします。TS-453Be (Celeron J3455) では 0x2e から 0x48 になります。
- 起動時にスピーカーのミュートを解除し、音声案内が鳴るようにしました。
- 再起動した後、App Center でアプリをもう一度有効にしてください。QTS はファームウェアを更新するたびに、QNAP の署名の無いアプリを無効にします。

入れ方: 下の `UnofficialFW.qpkg` をダウンロードし、App Center の「手動でインストール」で NAS に入れます。アプリを開いて「ベータも使う」を選んで保存し、「今すぐ確認」「インストール」の順に押します。先にバックアップを取ってください。詳しくは [README](https://github.com/zakinko/qnap-unofficial-fw/blob/main/README.ja.md) にあります。

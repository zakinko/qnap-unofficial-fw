QTS 6.1.0.3696 (Public Beta 2) for the TS-x53B and TS-x53Be. Tested on a TS-453Be only.

- Loads the current Intel microcode at boot. On the TS-453Be (Celeron J3455) it goes from 0x2e to 0x48.
- Releases the speaker mute at boot, so the voice alerts can be heard.
- After the restart, enable the app again in App Center. QTS disables apps without a QNAP signature after every firmware update.

TS-x53B / TS-x53Be 用の QTS 6.1.0.3696 (Public Beta 2)。試したのは TS-453Be だけです。

- 起動時に Intel の最新の microcode を読み込みます。TS-453Be (Celeron J3455) では 0x2e から 0x48 になります。
- 起動時にスピーカーのミュートを解除し、音声案内が鳴るようにしました。
- 再起動した後、App Center でアプリをもう一度有効にしてください。QTS はファームウェアを更新するたびに、QNAP の署名の無いアプリを無効にします。

# Unofficial firmware for QNAP NAS

[日本語](README.ja.md)

Runs a newer QTS on models that QNAP has left out of it. This is not a QNAP
product, and QNAP will not support a NAS that runs it.

The app looks for a release here, downloads the official firmware of a similar
model from QNAP, checks QNAP's signature on it, adds what your model needs, and
installs the result, all on the NAS. No file of QNAP is in this repository or
in its releases.

## Models

| Model | State |
|---|---|
| TS-453Be | QTS 6.1.0.3696 (Public Beta 2) runs, installed and rebooted several times |
| TS-253B, TS-453B, TS-653B, TS-253Be | same generation, not tested |
| TS-453BT3 | not offered: its Thunderbolt parts are not handled |

QTS 6.1 is itself a beta. Do not put it on a NAS that holds your only copy of
anything.

## Installing

You need QTS 5.2 on the NAS, 3 GB of free space and a backup.

1. Download `UnofficialFW.qpkg` from the releases.
2. Install it in App Center with "Install Manually". It carries no QNAP
   signature, so App Center has to be told to allow such an app.
3. Open "Unofficial Firmware", choose whether you want beta releases, and press
   "Check now", then "Install".
4. Restart the NAS when the page says so.
5. Enable the app again in App Center. QTS disables apps without a QNAP
   signature at the first start after every firmware update.

After that the app looks once an hour. It downloads and builds a new release by
itself, and leaves a note in the system log; installing it and restarting stay
buttons.

## CPU microcode

The BIOS of these models carries old microcode and QTS brings none. A release
names the microcode for each CPU; the app downloads the one file for the CPU of
the NAS from Intel (17 KB for the Celeron J3455), checks it, and puts it in
front of the initrd, where Linux loads it at the start of every boot. The BIOS
is not touched. The page shows the revision that is running.

For AMD a release can name the file of a CPU family in linux-firmware, for
example `amd-fam17h` for `microcode_amd_fam17h.bin` (22 KB). None of the models
above has an AMD CPU, so this was only tried in QEMU: Linux finds the file and
picks the right revision for an EPYC of family 17h. AMD does not publish the
microcode of every CPU; the Ryzen Embedded V1500B is not in there.

## If it does not start

The boot disk has two copies of the firmware, and the NAS starts them in turn.
An update writes only the copy that is not running. If the new one does not
come up, switch the NAS off and on again, and the old one starts.

Five minutes after a start with the app enabled, the new firmware is copied
over the old one, which is kept in the app's `data/previous`. To go back to it,
run `sh sync.sh restore` as root in the app's directory and restart.

## What is changed

- The settings of the board (fan, disk slots, LEDs) and the drawings of the
  model, taken from the QTS 5.2 that your NAS runs.
- The model name and the CPU name in two configuration files.
- The speaker is unmuted at boot; the kernel of the later models has no driver
  for the pin that does it on this CPU.
- Three firmware files of the Intel GPU, from linux-firmware on kernel.org.
- The signature check also accepts a key that is made on your NAS and never
  leaves it. QNAP's own check stays.
- The updater writes one boot slot instead of both, and does not touch the
  firmware of other chips.

## Another repository

The app can follow another repository, a private one too: put its name and a
fine-grained access token that may only read the contents of that repository in
the app's settings. A release needs `manifest.json`, which
`mkmanifest.py` makes from a file like `releases/current.json`.

## Licence

The code here is under the 2-clause BSD licence. QTS is QNAP's.

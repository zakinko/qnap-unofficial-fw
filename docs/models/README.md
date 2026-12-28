# QNAP NAS models

[日本語](README.ja.md)

What is inside each QNAP NAS, old ones included: the CPU it left the factory
with, whether that CPU can be replaced, memory, the last firmware and the BIOS.
452 models. This is not a QNAP document.

| Linux architecture | What it is | Models |
|---|---|---|
| [x86_64](x86_64.md) | 64-bit Intel and AMD | 332 |
| [x86](x86.md) | 32-bit Intel Atom | 7 |
| [aarch64](aarch64.md) | 64-bit ARM | 32 |
| [armv7](armv7.md) | 32-bit ARM, hard float | 35 |
| [armv5](armv5.md) | older Marvell ARM | 43 |
| [ppc](ppc.md) | 32-bit PowerPC | 2 |

The CPU is not known yet for: TS-100.

Which models take the same firmware file: [firmware.md](firmware.md).

What differs between sibling models (ports, slots, display, size): [compare.md](compare.md).

The same hardware under other names (Fujitsu, ELECOM, I-O DATA, Alexon, Cisco, Christie): [oem.md](oem.md).

`models.tsv` holds everything in one table; the pages are made from it.

## Columns

- **Factory CPU**: every CPU QNAP sold the model with, separated by "/".
- **CPU replaceable**: a soldered CPU cannot be changed. A socket only means
  that it comes out. QNAP does not support a swap, and the BIOS has to know the
  new CPU.
- **Factory memory**: the sizes sold, and how they were made up where that is
  known.
- **Official maximum**: QNAP's figure. "Reported working" is what somebody ran
  beyond or up to it, and is no promise for another memory module.
- **Firmware**: the newest on QNAP's download page on 27 December 2026.
  "Final" means QNAP has ended updates for the model. The name below it is
  the firmware file; models with the same name take the same file.
- **BIOS**: the newest that QNAP offers for download. "none" means that none is
  offered; the NAS still has one, and firmware updates can carry a newer one.
- **OS updates**: QNAP's own status for QTS and QuTS hero updates: "Full",
  "Limited", or the date and the version they stopped at.
- **Technical support**: QNAP's status for support, or the date it ends or
  ended. The two do not go together: many models still get new firmware after
  their technical support has ended, and an old model can get a late fix after
  both dates. The date in the Firmware column is what was really released.
- **Also sold as**: the same hardware under another name. oem.md says how sure each one is.

## Before you change anything

Opening the NAS to change the CPU, or fitting more memory than the official
maximum, is at your own risk and may cost you the warranty. Have a backup, keep
the original parts, and test the memory before you trust it.

## Checking your own NAS

```sh
grep -m1 'model name' /proc/cpuinfo   # CPU
grep -m1 microcode /proc/cpuinfo      # its microcode
grep MemTotal /proc/meminfo           # memory
lspci -nn | grep -i sata              # SATA controllers
```

## Sources

QNAP's product pages, press releases, hardware manuals, product support status
and download pages, read in December 2026; the contents of QNAP's firmware; NAS
we have here; reviews, for the exact CPU of some models; and, where it says "reported", posts by owners. Sockets follow from the
CPU model. Corrections are welcome as an issue, with the output of the commands
above.

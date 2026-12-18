# Licences of the files in this folder

Copyright (C) 2026 Pre-Failure Research Group LLC, except where a file below is marked as third-party.

This list says which licence covers each file in `experimental/i586-r2/`. It was added on December 11, 2026 to close licensing gaps found in an audit of this folder. It was updated on December 18, 2026 for the files added that day.

## GNU General Public License v3.0 only (GPL-3.0-only)

Pre-Failure Research Group's own code, and copies or excerpts of it. See [LICENSE](../../LICENSE).

- `build-scripts/assemble_i586.sh`, `build-scripts/assemble_i586_r2.sh`, `build-scripts/collect_source_i586.sh`, `build-scripts/rebuild_check_i586.sh`, `build-scripts/isa_audit.py` and `build-scripts/isa_gate.py`. Each also carries an SPDX line.
- `build-evidence/grub.cfg`: a copy of the image's boot menu, which is one of PFRG's boot scripts.
- `build-evidence/grub.cfg.diff` and `build-evidence/init.diff`: the lines that changed in the image's boot menu and in its `init` boot script, compared with the published image. Both scripts are PFRG code.
- `build-evidence/assemble-script-diff-r1-to-r2.txt`: the lines that changed between the two build scripts above.

## Third-party: GPL-2.0-only (BusyBox)

- `build-evidence/busybox-config.txt`: the build configuration for BusyBox 1.36.1, written by BusyBox's own configuration tool. It is part of the configuration used to build the image's BusyBox, so it is distributed under BusyBox's licence, the GNU General Public License v2.0 only. The BusyBox source it applies to is identified by the hashes in `build-evidence/busybox-source-sha256.txt`.

## Third-party: bzip2 licence

- `licenses/bzip2-in-busybox-1.36.1-LICENSE.txt`: copied unchanged from the BusyBox 1.36.1 source. It is the notice for the bzip2 code in BusyBox, Copyright (C) 1996-2006 Julian R Seward.

## Creative Commons Attribution 4.0 International (CC BY 4.0)

Every other file in this folder is documentation or a record, and is licensed CC BY 4.0. See [LICENSE-DOCS](../../LICENSE-DOCS). This includes:

- `README.md`, `BUILD.md`, `THIRD-PARTY-NOTICES-i586-r2.md`, this file, `MANIFEST-i586-experimental-r2.txt`, `SHA256SUMS.txt` and `pfrg-stb-i586-experimental-r2.iso.sha256`.
- `STB-Pentium3-Physical-Test-Guide-v6-2026-12-18.pdf` and the four PDFs in `records/`.
- `build-evidence/README.diff`, which shows the note added to the documentation inside the image.
- The other files in `build-evidence/`: logs, checks, checksums, compiler versions and lists of BusyBox applet names.
- `test-logs/`: the emulator settings and serial output of the four emulation runs. Text that a third-party program printed during a run, such as the Linux kernel's boot messages, is quoted as a record of what it printed; that program keeps its own licence.

## Not in this folder

The experimental ISO and the BusyBox and glibc source archive are downloads on the [experimental release page](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/releases/tag/stb-i586-experimental-r2). Their licences are in `THIRD-PARTY-NOTICES-i586-r2.md`.

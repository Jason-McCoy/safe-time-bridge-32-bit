# Third-party notices: experimental i586-r2 image

Prepared December 18, 2026, for `pfrg-stb-i586-experimental-r2.iso` (SHA-256
a1b4691083acc27eec8000c19bb43449cc79ffe130c7ae4d8ec84fc3c9b4f077). Prepared by Claude for Jason McCoy. These
notices are not legal advice and have not had legal review. Checks described here are PFRG's own, done with AI
assistance, not independent.

This image is the published image, `pfrg-stb-i386-test.iso`, with four programs replaced and some labels
changed. Read this file together with the published image's
[THIRD-PARTY-NOTICES.md](../../THIRD-PARTY-NOTICES.md), which covers everything the two images share.

## What carries over unchanged

Sections 1 and 3 to 9 of the published notices apply to this image: the Linux kernel, GRUB, the shared GNU C
Library (2.39-0ubuntu8.9), the GCC runtime libraries, the Rust standard library, the time-zone data, the Debian 10
programs and the licence texts. The build checked each reused part against the published manifest before using it
(`build-evidence/manifest-check.txt`). On December 18, 2026 the two images were also compared file by file: 577 of
581 files are identical, including all 545 GRUB modules. The four that differ are the boot menu, the packed root
file system, the boot catalog, and `eltorito.img`, where only seven bytes of disc-position data differ.

The source for those parts is in the
[published source release](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/releases/tag/stb-i386-source-2026-10-23).

Section 2 (Alpine's BusyBox 1.37.0 with utmps, skalibs and musl) does **not** apply. That program is not in this
image. Sections A and B below replace it.

## A. BusyBox (`/bin/busybox`)

- What: BusyBox 1.36.1, built from Ubuntu's source package busybox 1:1.36.1-6ubuntu3.1, including Ubuntu's
  patches. Version string "BusyBox v1.36.1 (2026-11-30 20:57:51 UTC)". Statically linked.
- Licence: GPL-2.0-only. Checked December 18, 2026 in the source package: BusyBox's own `LICENSE` file says
  version 2 is the only version that applies. The text is [licenses/GPL-2.0.txt](../../licenses/GPL-2.0.txt).
- Its bzip2 compressor is based on bzip2 1.0.4, Copyright (C) 1996-2006 Julian R Seward, under the bzip2
  licence. The notice, copied unchanged from the BusyBox source, is
  [licenses/bzip2-in-busybox-1.36.1-LICENSE.txt](licenses/bzip2-in-busybox-1.36.1-LICENSE.txt).
- Source: in `stb-i586-r2-source-busybox-glibc.tar` (see "Source" below), with the exact build configuration.
- Not checked: the copyright line of every file inside BusyBox.

## B. GNU C Library inside BusyBox

- What: Ubuntu glibc 2.39-0ubuntu8.12, linked statically into `/bin/busybox`. This is a different version from the
  shared library in the image (2.39-0ubuntu8.9).
- Licence: LGPL-2.1-or-later for most of the library, with the other notices in its copyright file. Ubuntu's
  `debian/copyright` in 2.39-0ubuntu8.12 is byte for byte the one in 2.39-0ubuntu8.9 (SHA-256
  d3c95b56...1bade265), and the main source file is the same, so section 4 of the published notices and
  [licenses/LGPL-2.1.txt](../../licenses/LGPL-2.1.txt) and
  [licenses/glibc-LICENSES.txt](../../licenses/glibc-LICENSES.txt) apply here too.
- Relinking: LGPL-2.1 section 6 lets a user relink the program with a changed glibc. The complete BusyBox source,
  its configuration and the build commands are published for that ([BUILD.md](BUILD.md)). Legal review is still
  open.
- Source: in `stb-i586-r2-source-busybox-glibc.tar`.

## C. GCC code inside BusyBox

GCC 13.3.0-6ubuntu2~24.04.1 start-up and helper code is linked into BusyBox, under GPL-3.0-or-later with the GCC
Runtime Library Exception 3.1. It is the same GCC package as in section 5 of the published notices, and its source
is in the published Ubuntu source archive.

## D. The three rebuilt PFRG programs

`t/linux_bridge`, `t/stb_run` and `t/shift_migrate` are PFRG's own code, GPL-3.0-only. They were built from the
same commit (46e235f) with the same Rust 1.99.0 as the published ones, for Rust's `i586-unknown-linux-gnu` target.
Section 6 of the published notices covers the Rust standard library inside them.

## Source

| Part | Where its source is |
|---|---|
| BusyBox 1.36.1 and glibc 2.39-0ubuntu8.12 | `stb-i586-r2-source-busybox-glibc.tar`, 21,698,560 bytes, SHA-256 65a57d09828b8d5da72fffeb0588a23e5e5160708b52b0f0798fa7d0d7629464. Attached to the [experimental release](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/releases/tag/stb-i586-experimental-r2) |
| PFRG's programs | [stb-i386-source-pfrg.tar.gz](../../stb-i386-source-pfrg.tar.gz), plus the label changes made by `build-scripts/assemble_i586_r2.sh` |
| Everything else | The published source release linked above |

On December 18, 2026 a GitHub Actions job downloaded the BusyBox and glibc source from Ubuntu's archive, checked it
against Ubuntu's signed index, and rebuilt all four changed programs. All four matched the image byte for byte. See
[BUILD.md](BUILD.md).

The image itself carries none of these texts; they are published beside it.

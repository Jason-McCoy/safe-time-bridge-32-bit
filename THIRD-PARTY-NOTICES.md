# Third-party notices

Prepared December 16, 2026, last revised December 18, 2026, for the Safe Time Bridge 32-bit test image
`pfrg-stb-i386-test.iso` (SHA-256 d92e9f1947d5d9867aa9f4e1ce9e408a8c50caf8c66ca7b707ec91946d1d4957,
built 2026-10-23 16:07:04 UTC from commit 46e235f). These notices are not legal advice and have not had
legal review. Each entry says how its licence was checked.

The image contains programs written by Pre-Failure Research Group LLC (PFRG) and programs and data
written by others. PFRG's own programs are licensed GPL-3.0-only (see LICENSE). Everything listed
below keeps its own licence. Nothing in PFRG's licence changes the licence of these parts.

## 1. Linux kernel (`/boot/vmlinuz`)

- What: Alpine Linux `linux-lts` 6.12.114-0-lts for x86 (32-bit), as published by Alpine.
- Licence: GPL-2.0-only, with the Linux syscall note.
- Checked: licence name from the Linux project's own COPYING; not re-read today.
- Source: Linux 6.12 with patch 6.12.114, and Alpine's aports build files (recipe, patches and kernel
  configuration) at commit 6a0c60d3 (founder-performed trace, December 2026). Collected on Jason's phone:
  on December 17, 2026 the upstream files matched the SHA-512 in Alpine's recipe (first 128 bits
  compared), and the recipes were exported from git with AI assistance; all files listed in their SHA-512
  sums match. On December 17, 2026 Jason's release script checked the full
  SHA-512 of all 21 files listed in the kernel recipe, and all matched. Founder-performed; collected with AI assistance, not independently checked. This source
  matches the kernel in the image by version and build timestamp, not byte for byte. See "Where to get
  the source".

## 2. BusyBox (`/bin/busybox` in the initramfs)

- What: Alpine `busybox-static` 1.37.0 (version string "BusyBox v1.37.0 (2025-11-21 22:40:56 UTC)"),
  statically linked.
- Licence: GPL-2.0-only. GPL-2.0 text: BusyBox's own LICENSE file, inside busybox-1.37.0.tar.bz2 in the
  Alpine source archive; `licenses/GPL-2.0.txt` (section 9) is the same licence.
- Also linked into this static program, per Alpine's BusyBox build recipe (founder-performed read,
  December 15, 2026): utmps 0.1.3.1-r0 (ISC) and skalibs 2.14.4.0-r0 (ISC), with the musl C library
  1.2.5-r10 (MIT). Their copyright notices must ship with the image (section 9). They were collected with AI assistance, not independently checked, on December 17, 2026: utmps 0.1.3.1 COPYING and skalibs 2.14.4.0 COPYING
  (ISC, Copyright (c) Laurent Bercot), and musl 1.2.5 COPYRIGHT (MIT, Copyright (c) 2005-2020 Rich Felker,
  et al., with notes on third-party code inside musl). On December 17, 2026, on Jason's phone, all three
  matched the files inside the official releases from skarnet.org and musl.libc.org
  (founder-performed; collected with AI assistance, not independently checked).
- Source: BusyBox 1.37.0 from Alpine's aports at commit 2e97d754 (not the kernel's commit
  6a0c60d3). On December 17, 2026 Jason's release script checked the full SHA-512 of all 72 files listed
  in that recipe, and all matched (founder-performed; collected with AI assistance, not independently checked).
- Source of the three libraries: utmps 0.1.3.1, skalibs 2.14.4.0 and musl 1.2.5, with Alpine's build
  recipes and patches at commit 2e97d754, in the BusyBox library source archive
  (`stb-i386-source-busybox-libs.tar`). On December 17, 2026, on Jason's phone, every file listed in those
  recipes matched its SHA-512
  (founder-performed; collected with AI assistance, not independently checked).
  These versions come from Alpine's recipe; they were not matched byte for byte to the code inside the
  BusyBox program in the image.

## 3. GRUB 2 (boot loader, modules under `/boot/grub`, `EFI.IMG`)

- What: GRUB 2.12, Ubuntu packages grub-pc-bin, grub-efi-amd64-bin and grub-common
  2.12-1ubuntu7.3. 565 module files plus the font file were matched byte for byte to these packages.
- Licence: GPL-3.0-or-later ("Files: *" in the copyright file of Ubuntu's grub2 2.12-1ubuntu7.3
  source package, read December 16, 2026). That file also lists a CC-BY-SA-3.0 and MIT (Expat)
  "starfield" theme; no GRUB theme files are in the image (checked against the full list of files in
  the image).
- Font `unicode.pf2`: built from GNU Unifont by Ubuntu's grub-common package. Unifont glyphs:
  GPL-2.0-or-later (copyright file of Ubuntu's unifont 15.1.01-1build1 source package, read
  December 16, 2026; copyright holders listed there).
- Source: Ubuntu source packages grub2 2.12-1ubuntu7.3 (and grub2-unsigned) and unifont,
  from snapshot.ubuntu.com.

## 4. GNU C Library (glibc) and the 32-bit loader

- What: Ubuntu libc6-i386 2.39-0ubuntu8.9 (`/usr/lib32/libc.so.6`, `ld-linux.so.2` and the other
  32-bit glibc libraries in the image).
- Licence: LGPL-2.1-or-later for most of the library; the utilities GPL-2.0-or-later; parts under
  the 4.4BSD, ISC, Sun RPC, CMU, Intel and other notices listed in the copyright file of Ubuntu's
  glibc 2.39-0ubuntu8.9 source package (read December 16, 2026). That file should ship with the
  image as the glibc notice.
- Statically linked program: `t/stb_guard_exec` contains glibc code (static link). Under
  LGPL-2.1 section 6, a user must be able to relink it with a changed glibc. PFRG publishes the
  complete source of stb_guard_exec and its build command, which allows that. (Legal review is
  still open.)
- Source: Ubuntu source package glibc 2.39-0ubuntu8.9.

## 5. GCC runtime libraries

- What: Ubuntu lib32gcc-s1, lib32atomic1 and lib32stdc++6 14.2.0-4ubuntu2~24.04.1
  (`libgcc_s.so.1`, `libatomic.so.1`, `libstdc++.so.6`), plus GCC start-up and helper code
  linked into every PFRG C program by GCC 13.3.0.
- Licence: GPL-3.0-or-later with the GCC Runtime Library Exception 3.1. The exception lets
  programs compiled by GCC carry this code under their own licence.
  Checked against the copyright files of Ubuntu's gcc-14 14.2.0-4ubuntu2~24.04.1 and gcc-13
  13.3.0-6ubuntu2~24.04.1 source packages (read December 16, 2026), which list libgcc, libatomic and
  libstdc++-v3 under this exception.
- Source: Ubuntu source packages gcc-14 14.2.0-4ubuntu2~24.04.1 and gcc-13 13.3.0-6ubuntu2~24.04.1.

## 6. Rust standard library (inside `t/linux_bridge`, `t/shift_migrate`, `t/stb_run`)

- What: Rust 1.99.0 (rustc b940084d7eb6a299eb4bfeb8e34901bc051e7ac4, 2026-09-28): std, core,
  alloc, panic_unwind, compiled into each program.
- Licence: MIT OR Apache-2.0 (the Rust project's COPYRIGHT file). Copyright (c) The Rust Project
  Contributors.
- Libraries that Rust's standard library itself depends on, found by name in the three programs'
  symbols (versions from the Rust 1.99.0 library source, checked against its signed release
  manifest hash 3f1f9b7e...0aadb77a):

  | Crate | Version | Licence (from its Cargo.toml) | Copyright line in its MIT licence file |
  |---|---|---|---|
  | addr2line | 0.27.1 | Apache-2.0 OR MIT | Copyright (c) 2016-2018 The gimli Developers |
  | gimli | 0.34.0 | MIT OR Apache-2.0 | Copyright (c) 2015 The Rust Project Developers |
  | object | 0.39.1 | Apache-2.0 OR MIT | Copyright (c) 2015 The Gimli Developers |
  | miniz_oxide | 0.9.1 | MIT OR Zlib OR Apache-2.0 | Copyright 2013-2014 RAD Game Tools and Valve Software |
  | adler2 | 2.0.1 | 0BSD OR MIT OR Apache-2.0 | (no copyright line in its MIT file) |
  | rustc-demangle | 0.1.28 | MIT/Apache-2.0 | Copyright (c) 2014 Alex Crichton |

  The versions of adler2 and object are not visible in the binaries; they are the versions that
  Rust 1.99.0's standard library uses. Other standard-library dependencies (for example hashbrown,
  libc, cfg-if) may be compiled in without their names showing in the symbols. The Rust 1.99.0
  `COPYRIGHT-library.html` (copyright notices for the Rust standard library) ships as
  `licenses/Rust-COPYRIGHT-library.html`. It comes from the Rust 1.99.0 rustc package for x86_64; the i686
  rust-std package used for the build does not contain it. That package's SHA-256 matches the Rust 1.99.0
  release manifest (the manifest's signature was not checked). It names gimli, rustc-demangle, hashbrown,
  libc and cfg-if, but not addr2line, object, miniz_oxide or adler2; those four are named in the full
  `COPYRIGHT.html` of the same package, which ships as the release file `Rust-COPYRIGHT-full.html`.
- PFRG's Rust package itself (`stb-bridge`, crate safe_time_bridge 0.14.0) has no third-party
  crates: its Cargo.lock lists only itself.
- For these MIT-licensed parts the MIT licence text must ship with the image:

  > Permission is hereby granted, free of charge, to any person obtaining a copy of this software
  > and associated documentation files (the "Software"), to deal in the Software without
  > restriction, including without limitation the rights to use, copy, modify, merge, publish,
  > distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the
  > Software is furnished to do so, subject to the following conditions:
  >
  > The above copyright notice and this permission notice shall be included in all copies or
  > substantial portions of the Software.
  >
  > THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING
  > BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
  > NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
  > DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  > OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

## 7. Time-zone data

- What: `/t/zoneinfo` and `/usr/share/zoneinfo/America/*` in the initramfs: Ubuntu tzdata and
  tzdata-legacy 2026c-0ubuntu0.24.04.1 (copied from the build computer). All 458 files match
  these packages byte for byte (checked December 16, 2026 against Ubuntu's signed archive).
- Licence: public domain (IANA tz database), per the copyright file of Ubuntu's tzdata
  2026c-0ubuntu0.24.04.1 source package. The packaging adds ICU data files under the ICU licence;
  those files are not in this image.
- Source: Ubuntu source package tzdata 2026c-0ubuntu0.24.04.1 (in the Ubuntu source archive).
- `/oldtz/zoneinfo` is a tiny test zone that PFRG's build script makes with `zic` from three lines
  of its own text (GPL-3.0-only, as part of the build script).

## 8. Debian 10 (buster) i386 programs (`/legacy/*`) and their libraries

- What: unmodified programs used as test subjects: date, touch, stat, ls (coreutils), gawk,
  dash, redis-server and redis-cli (Redis 5), with their libraries (libjemalloc2, liblua5.1-0,
  libhiredis0.14, lua-cjson, lua-bitop, libselinux1, libpcre3, libmpfr6, libgmp10, libsigsegv2,
  libreadline7, libtinfo6).
- Licences, from each package's own `debian/copyright` (all 18 source packages' copyright files were
  read with AI assistance; this is not an independent or legal review):
  - gawk, readline, coreutils: GPL-3.0-or-later
  - libsigsegv: GPL-2.0-or-later
  - GMP: LGPL-3.0-or-later or GPL-2.0-or-later
  - MPFR: LGPL-3.0-or-later
  - hiredis, PCRE: BSD-3-Clause
  - jemalloc: BSD-2-Clause
  - Lua 5.1, lua-bitop: MIT
  - lua-cjson: MIT, plus a Lucent notice
  - libselinux: public domain
  - dash: BSD-3-Clause, plus GPL-2.0-or-later for the mksignames output
  - Redis: BSD-3-Clause, plus BSD-2-Clause (LZF) and MIT (Lua)
  - ncurses: MIT-style, plus X Consortium, University of California BSD-3-Clause and Thomas Dickey
    notices
  - acl, attr: the libraries are LGPL-2.1-or-later; nothing from either package is in the image
- Coreutils' copyright file also lists University of California BSD notices (lib/fts.c, fts_.h) and an
  ISC notice (inet_ntop.c). Whether that code is compiled into the coreutils programs in this image
  was not checked, so the full coreutils copyright file ships with the release.
- Source: the 18 Debian source packages that were matched to their .dsc files (founder-performed,
  December 5, 2026). acl and attr are kept in the Debian source archive, although nothing from them
  is in the image.

## 9. Licence texts that must ship

These licence texts must ship with the image. The first twelve are in the `licenses/` folder beside the image;
where each of the others is, is given with it:

- `GPL-2.0.txt`: GPL-2.0 (from the glibc 2.39 source, file COPYING). SHA-256 8177f975...1b880643
- `LGPL-2.1.txt`: LGPL-2.1 (glibc 2.39 source, COPYING.LIB). SHA-256 dc626520...032fe551
- `glibc-LICENSES.txt`: notices for third-party code inside glibc (glibc 2.39 source, LICENSES). SHA-256 bba29819...6221c5bc
- `LGPL-3.0.txt`: LGPL-3.0 (GCC 14.2.0 source, COPYING3.LIB). SHA-256 a853c2ff...1a5f9d1c
- `GCC-RUNTIME-LIBRARY-EXCEPTION-3.1.txt`: GCC Runtime Library Exception 3.1 (GCC 14.2.0 source, COPYING.RUNTIME). SHA-256 9d6b43ce...bdc90f74
- `Rust-LICENSE-MIT.txt`: MIT, Rust project (Rust 1.99.0 rust-std i686, LICENSE-MIT). SHA-256 b71bd43a...e28b5ea1
- `Rust-LICENSE-APACHE.txt`: Apache-2.0 (Rust 1.99.0 rust-std i686, LICENSE-APACHE). SHA-256 62c7a1e3...b8a3636a
- `Rust-COPYRIGHT.txt`: Rust project COPYRIGHT file (Rust 1.99.0 rust-std i686). SHA-256 172020db...0782c4af
- `Rust-COPYRIGHT-library.html`: copyright notices for the Rust standard library (Rust 1.99.0 rustc x86_64
  package, share/doc/rust/COPYRIGHT-library.html; see section 6). SHA-256 5647be07...9d392c27
- `utmps-0.1.3.1-COPYING.txt`: utmps notice, ISC (collected with AI assistance, not independently checked; matches the official release from skarnet.org, founder-performed). SHA-256 0f415da7...d254fb97
- `skalibs-2.14.4.0-COPYING.txt`: skalibs notice, ISC (collected with AI assistance, not independently checked; matches the official release from skarnet.org, founder-performed). SHA-256 cadf2c7d...ce1cb77f
- `musl-1.2.5-COPYRIGHT.txt`: musl notice, MIT plus third-party notes (collected with AI assistance, not independently checked; matches the official release from musl.libc.org, founder-performed). SHA-256 f9bc4423...e22655af
- GPL-3.0: the repository's `LICENSE` file. It has the same words as GCC's COPYING3; the only
  differences are four web addresses written with https.
- `STB-debian-copyright-2026-12-15.txt`
  (SHA-256 179dc8f9b585e9ef00513830f4a28c1549ff6e617c4391929b97c7be3f603c55), the Debian copyright
  files for section 8. The BSD-2-Clause, BSD-3-Clause, ISC and MIT texts for the Debian packages are inside
  these files (collected with AI assistance, not independently checked).
- `STB-coreutils-copyright-2026-12-16.txt`
  (SHA-256 350c1a60923248396acdf5aa3d20cdd5156e82648b3411bf9dff3a16b1ce9c7e), the full coreutils
  copyright file (collected with AI assistance, not independently checked).
- `Linux-syscall-note` (SHA-256 8e378ab93586eb55135d3bc119cce787f7324f48394777d00c34fa3d0be3303f), the Linux kernel's syscall
  note, exported with AI assistance from the Linux 6.12.114 source (tag v6.12.114, commit
  85d82e0d7c2dfd3e75d34f35b7ebbf41f45c9c4e, from github.com/gregkh/linux), not from Alpine's commit 6a0c60d3
  (collected with AI assistance, not independently checked). On December 17, 2026, on Jason's phone, it matched the copy inside
  linux-6.12.tar.xz (founder-performed; collected with AI assistance, not independently checked).
- `Rust-COPYRIGHT-full.html` (SHA-256 d518ae2d76bc7a1f0cbf0069b8deafb56efc39c2614cab74a859ef0b467f8373), the full Rust 1.99.0
  `COPYRIGHT.html` (Rust 1.99.0 rustc x86_64 package, share/doc/rust/COPYRIGHT.html; see section 6).
- the copyright files of glibc, GCC, GRUB and Unifont: `debian/copyright` inside each source package's
  `.debian.tar.xz` in the Ubuntu source archive (read December 16, 2026).

The two Debian copyright files, the Linux syscall note and `Rust-COPYRIGHT-full.html` ship as release files
beside the source archives. The SHA-256 values of the first three are the ones Jason's release script printed
on December 17, 2026. All four are listed in SOURCE-SHA256SUMS.txt.

On December 18, 2026, the Alpine, Debian and BusyBox library archives were downloaded again from their
publishers and packed by a GitHub Actions job, with AI assistance; not independently checked.

The image itself carries none of these texts; they are published beside it.

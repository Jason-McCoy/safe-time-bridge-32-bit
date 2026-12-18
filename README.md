# safe-time-bridge-32-bit
This is an ISO Safe Time Bridge 32 bit legacy test

[Safe Time Bridge project](https://pfrg.org/safe-time-bridge) · [Jason McCoy on ORCID](https://orcid.org/0009-0009-3119-2512)

## Test Safe Time Bridge

Safe Time Bridge is Jason McCoy and Pre-Failure Research Group’s Year 2038 research prototype for legacy 32-bit Linux. The public test image runs in QEMU. PFRG’s runs reached the results screen in about five minutes and reported 122 of 122 tests passing. Independent reproductions, failures, and setup problems are welcome.

1. [Download the 32-bit ISO](https://raw.githubusercontent.com/Jason-McCoy/safe-time-bridge-32-bit/main/pfrg-stb-i386-test.iso) and its [SHA-256 checksum](https://raw.githubusercontent.com/Jason-McCoy/safe-time-bridge-32-bit/main/pfrg-stb-i386-test.iso.sha256).
2. [Follow the QEMU reproduction guide](REPRODUCE.md) and [compare with PFRG’s published results](TEST_RESULTS.md).
3. [Report what you observed](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/issues/new?template=independent-test-report.yml) through GitHub Issues (sign-in required). Include your environment, the steps you tried, the expected and observed results, and any log you can share. You can also email [lumnira@proton.me](mailto:lumnira@proton.me?subject=Safe%20Time%20Bridge%20test%20report), PFRG’s [public research contact](https://pfrg.org/disclaimer#contact).

## Published image and build notes

Bootable 32-bit test image for PFRG Safe Time Bridge (legacy BIOS; USB stick or CD). SHA-256: d92e9f1947d5d9867aa9f4e1ce9e408a8c50caf8c66ca7b707ec91946d1d4957. Tested by booting this exact ISO in QEMU through its own menu: 122 of 122 tests passed, with every expected result reported (built from lab commit 46e235f on October 23, 2026; every scenario and its result is listed in TEST_RESULTS.md, because the test lab itself is private; controls, checks of the test machine and a recorded limit are counted separately from tests there). New in this image (October 23, 2026), most of it answering a review of the October 22 build by Nori, an AI reviewer (a Grok bot recruited by Jason McCoy) who tested the published ISO without the source code: a program started through stb_run now runs under two supervisors and a crossing guard that answer its own raw file-date system calls in program time (the known gap in the October 22 build), refuse and declare any attempt to set the clock, and close the other routes to true time (the boot time, the RTC device and files, socket timestamps); local time follows the true year's daylight-saving rules, and the image carries a current time-zone database for machines whose own is older; the shift must be whole 28-year cycles and a time before 1970 is refused; and the 2100-02-28 limit is tested on every path, including the kernel's own clock with no bridge running. Carried over from earlier builds: finding STB-CAL-001 (the 56-year shift's window ends at 2094-01-19 03:14:07 UTC; an 84-year shift carries programs to 2100-02-28, and past that date the helpers stop with no date); the fail-closed launcher, which refuses to start a program unless its helper matches the program's architecture and the system's own loader can load it; the kernel's clock shortcut (the vDSO) off in every boot entry; nftw, ftw and fts in program time; children through a dynamic 32-bit /bin/sh (2019 Debian dash); the 2019 Debian Redis 5 server as a long-running service; and shim 4, the clock coordinator, with a planned shift change from 28 to 56 years. Prior work: the 28-year shift at the center of this project is established Y2K technique ("system encapsulation": US Patent 5,852,824, filed 1997, now expired; commercial tools in 1999), and libfaketime already intercepts program time the same way; this project arrived at the shift independently and may add safety engineering around it, not yet independently verified (see PRIOR_ART.md). License: Pre-Failure Research Group's own code in this image (the Safe Time Bridge helpers, the launcher and its supervisors, the bridge and the test and boot scripts) is licensed under the GNU General Public License v3.0 only (GPL-3.0-only); see LICENSE. The documentation in this repository (README.md, REPRODUCE.md, TEST_RESULTS.md, PRIOR_ART.md, MANIFEST.txt and the independent test report form in .github/ISSUE_TEMPLATE) is licensed under the Creative Commons Attribution 4.0 International License (CC BY 4.0); see LICENSE-DOCS. Contains third-party software under its own licenses: the Linux kernel 6.12.114 and BusyBox 1.37.0 (GPL-2.0-only, from Alpine Linux 3.22), the GRUB 2.12 boot loader (GPL-3.0-or-later, Ubuntu 24.04), glibc 2.39 (LGPL-2.1-or-later, Ubuntu 24.04), the GCC 14 runtime libraries libgcc_s, libstdc++ and libatomic (GPL-3.0-or-later with the GCC Runtime Library Exception, Ubuntu 24.04), the Rust standard library compiled into the bridge (MIT or Apache-2.0), the time-zone database (tzdata, public domain, Ubuntu 24.04), and Debian 10 packages, each under the license in its Debian copyright file: coreutils and gawk (GPL-3.0), dash, Redis 5 and their libraries (every package, version and SHA-256 is listed in MANIFEST.txt). The exact Debian source packages for these components are in the Debian source archive; see "Where to get the source".

## Licence

Safe Time Bridge's own programs and build scripts are © 2026 Pre-Failure Research Group LLC and
are licensed under the GNU General Public License, version 3 only (GPL-3.0-only). The full text is
in `LICENSE`.

The documentation written by Pre-Failure Research Group LLC (this README and the other documents)
is licensed under the Creative Commons Attribution 4.0 International licence (CC BY 4.0). See
`LICENSE-DOCS`.

This test image also contains software and data written by others: the Linux kernel, BusyBox,
GRUB, the GNU C Library, the GCC runtime libraries, the Rust standard library, the IANA time-zone
data and unmodified Debian 10 programs. Each keeps its own licence. They are listed, with their
licences, in `THIRD-PARTY-NOTICES.md`.

The test image comes with no warranty. See section 15 of the GPL-3.0 and the third-party licences.

## Where to get the source

The source collected for this image is in this repository, the same place as the image itself, and
will stay available for as long as the image does. Files marked release asset are on this repository's
Releases page. There are five source archives, the licence files and one checksum file:

1. **Safe Time Bridge source** (`stb-i386-source-pfrg.tar.gz`, beside the image): the C and Rust
   source of all 41 PFRG programs in the image, the build scripts (`build_iso.sh`,
   `build_and_boot.sh`, `fetch_debian_i386.py`), the files the image carries unchanged, and the
   GitHub Actions workflow that built this image.
2. **Ubuntu source** (`stb-i386-source-ubuntu.tar`, release asset): the exact Ubuntu 24.04 source
   packages for GRUB, the GNU C Library, the GCC runtime libraries and the time-zone data
   (tzdata 2026c-0ubuntu0.24.04.1). It also holds the Unifont source, for the font GRUB uses, and the
   GCC 13.3.0 source, whose start-up code is compiled into the PFRG programs.
3. **Debian source** (`stb-i386-source-debian.tar`, release asset): the exact Debian 10 source
   packages for the Debian programs and libraries in the image. It also holds acl and attr, whose
   packages were fetched while the image was built; nothing from either is in the image.
4. **Alpine source** (`stb-i386-source-alpine.tar`, release asset): the source for the Linux kernel
   and BusyBox, with Alpine's build recipes, patches and configuration. This source matches the
   kernel and BusyBox in the image by version and build timestamp, not byte for byte.
5. **BusyBox library source** (`stb-i386-source-busybox-libs.tar`, release asset): the source of utmps
   0.1.3.1, skalibs 2.14.4.0 and musl 1.2.5, which are built into the BusyBox program, with Alpine's build
   recipes and patches. These versions come from Alpine's recipe and were not matched byte for byte to the
   image.
6. **Licence files**: the licence texts named in `THIRD-PARTY-NOTICES.md` are in the `licenses/` folder
   beside the image. Four more are release assets: `STB-debian-copyright-2026-12-15.txt` and
   `STB-coreutils-copyright-2026-12-16.txt`, the Debian copyright files; `Linux-syscall-note`, the
   Linux kernel's syscall note; and `Rust-COPYRIGHT-full.html`, the full Rust copyright notices.
7. **Checksums** (`SOURCE-SHA256SUMS.txt`, beside the image): the SHA-256 of each archive and
   licence file.

How this image was built: Ubuntu 24.04 (GitHub Actions `ubuntu-24.04` runner), GCC 13.3.0
(Ubuntu 13.3.0-6ubuntu2~24.04.1) with `gcc-multilib` and `libc6-dev-i386`, and Rust 1.99.0 with
the `i686-unknown-linux-gnu` target. The build scripts do not pin the Rust version, so use 1.99.0
to get the same programs. Image built 2026-10-23 16:07:04 UTC from commit
46e235f33be647c038dd51cd654fdf09d3343baf.

`t/stb_guard_exec` is statically linked with the GNU C Library (LGPL-2.1-or-later). Its complete
source and build command are part of item 1, so you can rebuild and relink it with a changed C
library.

Questions about the source: pre.failure.research.group@gmail.com

Rebuild check (Dec 16, 2026, done by Claude for PFRG; not an independent check): all 41 PFRG programs
were rebuilt from commit 46e235f with Ubuntu snapshot 20261015T000000Z packages (GCC 13.3.0-6ubuntu2~24.04.1,
glibc 2.39-0ubuntu8.9, binutils 2.42-4ubuntu2.10) and Rust 1.99.0, using the build script's own commands.
All 41 match the image byte for byte. The full image was not rebuilt, only the 41 programs. The binutils
version the original build used is not recorded.

## Acknowledgement

Nori, a Grok AI bot, reviewed Safe Time Bridge for weak spots on October 23, 2026, at Jason McCoy's
request. Code comments that say "Nori's review" mark the changes made in answer to its findings,
with the decision Jason McCoy took on each. This was AI-assisted feedback, not an independent review.

## Independent Testing Invitation — Year 2038 Challenge

Can a legacy 32-bit Linux application continue operating beyond January 19, 2038, without modifying its original source code?

Safe Time Bridge is an experimental compatibility and safety architecture developed by Pre-Failure Research Group (PFRG). Linux developers, security researchers, retrocomputing enthusiasts, students, and independent investigators are invited to test the published system.

### What is available

- [Bootable 32-bit Linux test ISO](pfrg-stb-i386-test.iso) and [SHA-256 checksum](pfrg-stb-i386-test.iso.sha256).
- [Step-by-step reproduction instructions](REPRODUCE.md): the exact QEMU command, the boot menu choice, the guest clock, how long it takes and the results screen to expect.
- [Documented test scenarios and expected outcomes](TEST_RESULTS.md).
- [Architecture context and prior art](PRIOR_ART.md).
- Recorded limitations and known failure conditions in the test results.
- [How to contribute](CONTRIBUTING.md) and [how to report a security problem privately](SECURITY.md).

The October 23, 2026 build reported **122 of 122 tests passing** in project testing. These results have not yet been independently reproduced by an unaffiliated human evaluator.

### Your challenge

Download the ISO, verify its checksum, and attempt to reproduce the published results in an isolated test environment. [REPRODUCE.md](REPRODUCE.md) gives every step. We particularly welcome investigations involving time-boundary failures, process supervision, clock access, compatibility with older applications, and unexpected system behavior.

Successful reproductions, negative results, and previously unknown failures are equally valuable. [Submit an independent test report](../../issues/new?template=independent-test-report.yml) with the environment, steps, expected and observed behavior, and supporting evidence. Remove sensitive information before submitting logs.

**No endorsement is requested. Independent evidence is the objective.**

Internal PFRG test results and independently submitted results must remain clearly distinguished.

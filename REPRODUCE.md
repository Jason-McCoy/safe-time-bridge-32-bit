# Reproducing the Safe Time Bridge test results

This page tells you how to boot the published test image and check its results yourself, on your own computer, without any access to Pre-Failure Research Group's private test lab.

What you will reproduce: the October 23, 2026 build of `pfrg-stb-i386-test.iso` boots, runs its own tests, and ends on a results screen. The published claim is **122 of 122 tests passed**, 12 of 12 controls showed the 2038 problem without a helper, 3 of 3 checks of the test machine passed, and 1 known limit was recorded ([TEST_RESULTS.md](TEST_RESULTS.md)).

Internal PFRG results and independently submitted results are kept apart. A run on your machine is evidence for your machine.

## 1. What you need

| | |
|:--|:--|
| Host | Any computer that runs QEMU. Tested by PFRG on Ubuntu 24.04 (x86-64). |
| Emulator | QEMU with the 32-bit PC system emulator, `qemu-system-i386`. On Ubuntu or Debian: `sudo apt install qemu-system-x86`. |
| Checksum tool | `sha256sum` (GNU coreutils) or any SHA-256 tool. |
| Memory | About 1 GB free (the guest is given 768 MB). |
| Disk | About 30 MB for the ISO. The guest runs from memory and writes nothing to disk. |
| Network | Not needed after download. The guest has no network. |
| Hardware acceleration | Not needed. The PFRG run used QEMU's software emulator (TCG). |

**Not supported:** UEFI-only boot. The tested path is legacy BIOS (QEMU's default `pc` machine). The image also carries a 64-bit UEFI boot loader made by its build tool, but booting the 32-bit kernel through UEFI has not been tested.

**Real hardware** is welcome too: see `README.md` at the top of the ISO for writing it to a USB stick or CD. That page states the hardware needs: an i686 CPU with CMOV and SSE2, legacy BIOS, 512 MB or more.

## 2. Download and check the image

```sh
git clone https://github.com/jason-mccoy/safe-time-bridge-32-bit.git
cd safe-time-bridge-32-bit
sha256sum -c pfrg-stb-i386-test.iso.sha256
```

Expected output: `pfrg-stb-i386-test.iso: OK`. The checksum is `d92e9f1947d5d9867aa9f4e1ce9e408a8c50caf8c66ca7b707ec91946d1d4957` and the file is 27,768,832 bytes. If it does not match, stop: you do not have the published image.

## 3. Boot it

This is the exact QEMU command PFRG used to boot this ISO before publishing it on October 23, 2026, with the file names shortened to the current folder. PFRG ran it again on November 27, 2026 and got 122 of 122:

```sh
qemu-system-i386 -machine pc -m 768 -smp 1 -accel tcg -display none -monitor none \
  -serial file:iso-serial.log -cdrom pfrg-stb-i386-test.iso -boot d
```

What each part does: a standard PC (`-machine pc`), 768 MB of memory, one CPU, software emulation (`-accel tcg`), no window (`-display none -monitor none`), everything the guest prints copied to `iso-serial.log`, and the ISO booted as a CD (`-cdrom ... -boot d`).

QEMU will sit with no output in the terminal. That is expected: the output goes to `iso-serial.log`. In a second terminal you can follow it:

```sh
tail -f iso-serial.log
```

**To watch the screen instead**, this variant leaves QEMU's display on and also starts the emulated hardware clock in 2040. PFRG ran it on November 27, 2026 and got the same result (122 of 122):

```sh
qemu-system-i386 -machine pc -m 768 -smp 1 -accel tcg \
  -rtc base=2040-01-01T00:00:00,clock=vm \
  -serial file:iso-serial.log -cdrom pfrg-stb-i386-test.iso -boot d
```

The `-rtc` option is optional. It changes only the "machine clock at boot" line, because the image sets the clock it tests with itself (section 4). On a computer with no screen, QEMU offers its display over VNC on 127.0.0.1:5900 instead of opening a window.

## 4. The boot menu and the guest clock

You do not need to type anything, and the first command gives you no way to: it is meant to run unattended.

- The GRUB menu (`set timeout=15`, `set default=0` in `/boot/grub/grub.cfg`) waits **15 seconds**, then starts its first entry, **ALL**: "PFRG Safe Time Bridge 32-bit test: ALL (post-2038 suite, then live 2038 crossing)".
- **The guest sets its own clock.** You do not set QEMU's clock. The image's own start-up script sets the guest kernel's clock, in memory only: first to **2040-02-15 00:00:00 UTC** for the post-2038 suite, then to **2038-01-19 03:13:07 UTC** for the live crossing of 03:14:07. It never writes a hardware clock, and nothing on your host is changed.
- Every menu entry boots the kernel with `vdso32=0` (the kernel's clock shortcut off), which the tests require.

You can confirm both in `iso-serial.log`. In PFRG's run with the first command, these lines appeared in this order:

```
machine clock at boot (hardware clock, untouched): 2026-11-27 18:23:42 UTC
test selected: all
== Post-2038 suite: kernel clock set to 2040-02-15 00:00:00 UTC (in memory only)
GUEST PASS  G0b the guest kernel clock is past 2038-01-19 (no simulated time)
== Live crossing: kernel clock set to 2038-01-19 03:13:07 UTC (in memory only)
GUEST PASS  C0 the kernel clock crossed the 32-bit limit live (2147483587 -> 2147483730) with every program running
```

The first line shows your own host's date: the image reports the clock it found, then sets its own. `test selected: all` shows the menu chose ALL by itself. The GRUB menu is also copied to the serial log, with ALL marked as selected.

The other two menu entries run only the suite or only the crossing. Use ALL to reproduce the published total.

You can read all of this in the image itself: `/boot/grub/grub.cfg` (the menu), and `/init` and `/stb/` inside `/boot/initrd.gz` (the start-up script, the tests, the list of expected results and the results screen).

## 5. How long it takes

In PFRG's runs with the command above (QEMU software emulation, Ubuntu 24.04 hosts), the image reached its results screen in **about 5 minutes** from QEMU starting, including the 15-second menu wait. On real hardware the image's own README says 5 to 10 minutes. A slower host takes longer; PFRG's own check gives up after 15 minutes.

The run is over when this line appears in `iso-serial.log`:

```
Photograph this screen. Hardware clock not changed. SAFE TO POWER OFF.
```

The guest then waits forever. Stop QEMU with Ctrl+C in its terminal.

## 6. The results screen you should see

At the end the screen clears and shows a summary, which is also written to `iso-serial.log`. To pull it out:

```sh
tr -d '\r' < iso-serial.log | sed 's/\x1b\[[0-9;]*[A-Za-z]//g' \
  | sed -n '/PFRG Safe Time Bridge - 32-bit test RESULTS/,$p'
```

The expected screen for ALL:

```
 PFRG Safe Time Bridge - 32-bit test RESULTS
================================================================
kernel: Linux 6.12.114-0-lts i686   test: all
cpu:    QEMU Virtual CPU version 2.5+
Post-2038 suite (shims 2 and 3)     28 of 28
Bridge chain                        10 of 10
2019 Debian programs                 7 of  7
Children through /bin/sh (dash)      8 of  8
2019 Redis service                   7 of  7
Shim 4 coordinator, shift change    15 of 15
Longer shifts, 2094 and 2100 limits 20 of 20
Local time (true-year rules)         9 of  9
Fail-closed launcher                13 of 13
stb_run supervisors                 12 of 12
Live 2038 crossing                   9 of  9
----------------------------------------------------------------
Tests:     122 of 122 passed
Controls:  12 of 12 showed the problem without a helper
Setup:     3 of 3 machine checks (32-bit, past 2038, clock put back)
Recorded limit, not counted as a pass: H9 (still there)
RESULT: PASS   (138 expected, 0 missing, 0 not as expected)
Photograph this screen. Hardware clock not changed. SAFE TO POWER OFF.
```

- One line per group, then the totals. A group's count includes its controls and setup checks; only the `Tests:` line counts tests.
- The `kernel` and `cpu` lines describe your machine, so they may differ (QEMU shows `QEMU Virtual CPU version 2.5+`).
- **Tests: 122 of 122 passed** is the published claim.
- Controls pass by *showing* the 2038 problem without a helper; they are not counted as tests.
- `RESULT: PASS` means every expected result was reported and was as expected. A result that never appears counts as a failure, not as a smaller total.
- Any failing line is listed under the totals, starting `GUEST FAIL`.

## PFRG's own runs (internal, not independent)

All three runs below were made by or for PFRG. They show the steps work; they are not independent verification.

| Date (UTC) | Host | Command | Time to results screen | Result |
|:--|:--|:--|:--|:--|
| 2026-10-23 | GitHub-hosted Ubuntu 24.04 runner | first command (section 3) | about 4.5 minutes | 122 of 122 tests, RESULT: PASS |
| 2026-11-27 | Ubuntu 24.04.5 cloud machine, QEMU 8.2.2 | first command (section 3) | 285 seconds | 122 of 122 tests, RESULT: PASS (138 expected, 0 missing, 0 not as expected) |
| 2026-11-27 | the same machine | second command, with `-rtc` and the display on | 280 seconds | 122 of 122 tests, RESULT: PASS (138 expected, 0 missing, 0 not as expected); group counts identical to the run above |

In the second command's run, the only line that differed was `machine clock at boot (hardware clock, untouched): 2040-01-01 00:00:21 UTC`; the image then set 2040-02-15 and 2038-01-19 03:13:07 itself, exactly as in the other runs. No key was pressed in any run.

## 7. Report what you found

Successful runs, failures and runs that would not boot are all useful. Please use the [independent test report form](../../issues/new?template=independent-test-report.yml) and include:

- your host OS and version, and `qemu-system-i386 --version` (or the real machine's CPU),
- the exact command you ran and the menu entry,
- the whole results screen, and `iso-serial.log` if you can attach it,
- how long it took.

Remove anything personal from logs before you post them.

## What this does not show

- A pass is evidence for the emulated machine (or your hardware), this kernel (Alpine Linux 6.12 LTS, i686) and the glibc 2.39 in the image. It is not evidence for your own programs.
- The source code of PFRG's helpers is not in this repository yet. You are testing the published binaries' behaviour, not reviewing their code.
- See the known limits in [TEST_RESULTS.md](TEST_RESULTS.md#known-limits-stated-not-hidden).

---

This document is licensed under the Creative Commons Attribution 4.0 International License (CC BY 4.0); see [LICENSE-DOCS](LICENSE-DOCS). The Safe Time Bridge code is licensed under the GNU General Public License v3.0 only (GPL-3.0-only); see [LICENSE](LICENSE).

*"Don't trust me or anyone else; trust the best truth available."* - Jason McCoy

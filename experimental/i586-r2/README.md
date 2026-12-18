# Experimental i586 build, revision 2 (Pentium III compatibility)

**Experimental: physical Pentium III validation pending.**

This folder documents an experimental, separately named build of the Safe Time Bridge 32-bit test image, intended for P6-class CPUs without SSE2; tested in emulation on Pentium II and III models. No Pentium Pro has been tested. It is a compatibility build of the same project, not a replacement. The published image, `pfrg-stb-i386-test.iso` (SHA-256 `d92e9f1947d5d9867aa9f4e1ce9e408a8c50caf8c66ca7b707ec91946d1d4957`), and its download links in the main README are unchanged.

## Read this first

- **No physical-hardware validation yet.** Every result below is from emulators. No physical machine has run this image.
- **Memory, for a first test on real hardware: 256 MB or more is recommended.** In emulation (Bochs 2.7, Pentium III model), 128 MB is the lowest amount that passed and 64 MB failed to boot. The absolute minimum is undetermined. A machine with 128 MB installed may have less usable memory, because the BIOS, video and other hardware can reserve some. See "Memory tests" below.
- **The README inside the image says 512 MB or more.** That text came from the published image before the memory tests, and it can't change without changing the image's checksum.
- **H9 is unresolved.** It is a recorded limit, and a suite PASS includes it. Redis's binary save file is not migrated across the 28-year shift, so a key saved with a 10-minute expiry would live 28 years after the shift.
- **The ISO is not in this folder.** It is a download on the [experimental release page](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/releases/tag/stb-i586-experimental-r2), marked as a pre-release. Check it against the SHA-256 below.

## What it is

| | |
|---|---|
| File | `pfrg-stb-i586-experimental-r2.iso` |
| SHA-256 | `a1b4691083acc27eec8000c19bb43449cc79ffe130c7ae4d8ec84fc3c9b4f077` |
| Size | 28,258,304 bytes |
| Volume label | `PFRG_STB_I586X2` |
| Built | Dec 1, 2026, 00:00 UTC (Nov 30, 6:00 PM Central) |
| Base | The published image, every unchanged part checked byte for byte against its manifest |

**What changed from the published image, and nothing else:**
- The three Rust programs `linux_bridge`, `stb_run` and `shift_migrate` were rebuilt from the same source (lab commit 46e235f) with the same compiler (Rust 1.99.0). They were built for Rust's `i586-unknown-linux-gnu` target instead of `i686`, which removes SSE2.
- BusyBox was replaced. The published image's BusyBox is Alpine's 1.37.0, and it uses SSE2. This one is BusyBox 1.36.1, built from Ubuntu's source package 1.36.1-6ubuntu3.1: statically linked with Ubuntu's 32-bit glibc 2.39-0ubuntu8.12, with `-march=pentiumpro`, no MMX, SSE or SSE2, and 64-bit time. Applets that Alpine's build has and this one lacks: bbconfig, inotifyd, lzopcat, rfkill and unlzop. The image's scripts use none of them.
- Labels changed: "EXPERIMENTAL i586" in the boot menu and screen titles, the volume label, and a note at the top of the README inside the image.
- In revision 2, the results screen ends with "Photograph this screen. Check the hardware clock after shutdown." and "SAFE TO POWER OFF." The published image prints "Hardware clock not changed." there. That was never a measurement, because the image does not read the hardware clock back.
- The list of expected results and the script that counts them are byte for byte the published image's.

## Results, kept apart

| Kind | Status |
|---|---|
| Build | Built Dec 1, 2026, 00:00 UTC. The CPU-instruction gate found no unguarded SSE2 or newer instruction in any of the 72 ELF files. The published image's safety checks were kept: the test-build refusal, and `vdso32=0` on every boot entry. |
| Emulation | 122 of 122 tests, 12 of 12 controls, 3 of 3 setup checks, RESULT: PASS on QEMU 8.2.2 (default CPU), Bochs 2.7 Pentium III (`p3_katmai`), Bochs 2.7 Pentium II (`p2_klamath`) and Bochs 2.7 Pentium 4 (`p4_willamette`). These four runs used 768 MB, Dec 1, 2026, about 00:04 to 00:05 UTC. Under the same Bochs Pentium III model, the published image scored 72 of 122, RESULT: FAIL. |
| Rebuild check | On Dec 18, 2026, a GitHub Actions job rebuilt BusyBox and the three Rust programs from source. All four matched the image byte for byte. PFRG's own check, not independent. The finished ISO was not rebuilt. See [BUILD.md](BUILD.md). |
| Physical hardware | None yet. |

QEMU's `-cpu pentium3` model does not enforce the lack of SSE2, so it was not used as evidence. Bochs's Pentium III model refused every SSE2 instruction it was given.

## Memory tests

Run December 3, 2026 on this exact image under Bochs 2.7's Pentium III model (`p3_katmai`). Only the memory amount changed between runs. These are emulator results, not hardware results.

| Memory | Linux reported | Result |
|---|---|---|
| 768 MB | 757,168 kB | 122 of 122, PASS |
| 512 MB | 498,096 kB | 122 of 122, PASS |
| 256 MB | 238,912 kB | 122 of 122, PASS |
| 128 MB, run twice | 109,248 kB | 122 of 122, PASS both times |
| 64 MB, run twice | not reached | Failed to boot both times: "Kernel panic - not syncing: No working init found" |

- Nothing between 64 and 128 MB was tested, so 128 MB is the lowest amount that passed, not a minimum.
- The tests never started at 64 MB. The likely cause is that the image's in-memory file system does not fit, but the log does not prove it.
- The raw logs are in PFRG's private lab repository.

## Files

- `STB-Pentium3-Physical-Test-Guide-v6-2026-12-18.pdf`: the numbered guide for the first isolated physical test. Internal disks must be disconnected before booting (step 14).
- `BUILD.md`: how to build the four changed programs and the image, and the December 18 rebuild check.
- `THIRD-PARTY-NOTICES-i586-r2.md` and `licenses/`: notices for the parts that differ from the published image.
- `LICENSES.md`: which licence covers each file in this folder.
- `records/`: the earlier test guide (version 5, replaced by version 6), and public editions of the three dated records: the Phase 1 audit, Addendum 1 (build and emulation) and Addendum 2 (revision 2). They differ from PFRG's private originals only where those named private material or described the private lab's build scripts. The findings and numbers are the same.
- `MANIFEST-i586-experimental-r2.txt`: the SHA-256 of every part of the image. `pfrg-stb-i586-experimental-r2.iso.sha256`: the image's checksum.
- `build-scripts/`: `assemble_i586.sh` and `assemble_i586_r2.sh`, which build the image from the published ISO and the replaced parts; `collect_source_i586.sh` and `rebuild_check_i586.sh`, which collect the source and rebuild the four programs; and `isa_gate.py` and `isa_audit.py`, the CPU-instruction gate and audit.
- `build-evidence/`: the assembly log, the manifest check, the safety checks, the gate report, diffs of `init`, `README.md` and `grub.cfg` against the published image, diffs between revisions 1 and 2, compiler versions, BusyBox source hashes, configuration and applet lists, the kernel storage-driver check, and the step 23 check for guide v5.
- `test-logs/`: the serial output of all four emulation runs, and the Bochs settings used.
- `SHA256SUMS.txt`: checksums of every file in this folder.

## What is not shown yet

- Any physical machine: CD or USB boot on a real BIOS, real timing, real memory sizes, or a real board's clock.
- The smallest amount of memory that works.
- Pentium MMX and older CPUs lack CMOV, so they are not expected to work. This was not tested.
- Rebuilding the ISO from these scripts should give the same results, but not the same SHA-256, because packing records the time. The four changed programs do rebuild to the same bytes.

## Correction

Addendum 1 in `records/` says 94 of 94 of the Rust code's own tests passed. The correct total is 84 of 84 (41 + 20 + 4 + 9 + 0 + 10), the same as for the published image. It was an adding mistake; no test failed. The record is kept as it was written.

## Licences and source

Pre-Failure Research Group's own code in the image, and the scripts in `build-scripts/`, are licensed GPL-3.0-only (see [LICENSE](../../LICENSE)). The documentation in this folder is licensed CC BY 4.0 (see [LICENSE-DOCS](../../LICENSE-DOCS)). The source of the three rebuilt PFRG programs is in [stb-i386-source-pfrg.tar.gz](../../stb-i386-source-pfrg.tar.gz).

The source of BusyBox 1.36.1 (GPL-2.0-only) and of the glibc 2.39-0ubuntu8.12 statically linked into it (LGPL-2.1-or-later) is attached to the [experimental release](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/releases/tag/stb-i586-experimental-r2), beside the ISO, as `stb-i586-r2-source-busybox-glibc.tar`. The source of everything else in the image is in the [published source release](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/releases/tag/stb-i386-source-2026-10-23). See [THIRD-PARTY-NOTICES-i586-r2.md](THIRD-PARTY-NOTICES-i586-r2.md). None of this has had legal review.

"Don't trust me or anyone else; trust the best truth available." — Jason McCoy

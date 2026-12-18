# Building the experimental i586-r2 image

Written December 18, 2026 by Claude for Jason McCoy. Licensed CC BY 4.0; the scripts are GPL-3.0-only.

The image is the published `pfrg-stb-i386-test.iso` with four programs replaced and some labels changed. There are
two parts: build the four programs, then assemble the image.

## 1. Get the source

On Ubuntu 24.04, from the top folder of this repository, as root:

```
bash experimental/i586-r2/build-scripts/collect_source_i586.sh OUT
tar xf OUT/stb-i586-r2-source-busybox-glibc.tar
```

This downloads BusyBox 1:1.36.1-6ubuntu3.1 and glibc 2.39-0ubuntu8.12 from Ubuntu's archive as it was on December 1,
2026, and checks them against Ubuntu's signed index and the hashes recorded when the image was built.

## 2. Build the four programs

Use a throwaway Ubuntu 24.04 machine, because the script replaces its package sources. It needs `sudo` and `rustup`.

```
D=stb-i586-r2-source-busybox-glibc
bash experimental/i586-r2/build-scripts/rebuild_check_i586.sh \
    $D/busybox $D/build/busybox-config.txt stb-i386-source-pfrg.tar.gz NEW
```

The main commands inside it:

```
# BusyBox, with build-evidence/busybox-config.txt as .config (static, -m32 -march=pentiumpro, no MMX, SSE or SSE2, 64-bit time)
SOURCE_DATE_EPOCH=$(date -ud '2026-11-30 20:57:51' +%s) make oldconfig
make SKIP_STRIP=y busybox

# The three Rust programs, in stb-bridge/
cargo +1.99.0 build --release --target i586-unknown-linux-gnu --bin linux_bridge --bin shift_migrate --bin stb_run
```

| Tool | Version |
|---|---|
| GCC | 13.3.0-6ubuntu2~24.04.1 |
| glibc (libc6-dev-i386) | 2.39-0ubuntu8.12 |
| binutils | 2.42-4ubuntu2.11 |
| Rust | 1.99.0 (b940084d7 2026-09-28) |

To relink BusyBox with a changed glibc, build the changed glibc from the included source and repeat the BusyBox step
with it.

### Rebuild check, December 18, 2026

A GitHub Actions job ran both scripts. In every run, all four programs came out byte for byte the same as the ones
in the image:

| Program | SHA-256 |
|---|---|
| `busybox` | 70d3f7380452580365c8c3addb1511281400ce82024feda17502e196270e845e |
| `linux_bridge` | 826596ed9dfa61128ac83fe8f379177b1bf9f92e704772eae2bf35b053cf2aac |
| `shift_migrate` | 69cc207688cc94623c60cb7c674b44057f109c42ca62383a45c95db298d74504 |
| `stb_run` | f464a8eef2f97a3fe667326f440f03eb5653b0043716012ebab4389139169f03 |

- This is PFRG's own check, done with AI assistance, not an independent one.
- The exact commands used on November 30 were not kept. These were written from the build record, and the matching
  bytes are the evidence that they are equivalent.
- The match also confirms glibc 2.39-0ubuntu8.12, which until now rested on the build record alone.

## 3. Assemble the image

`assemble_i586_r2.sh` needs `libarchive-tools`, `cpio`, `binutils`, `python3`, `grub-pc-bin`, `grub-efi-amd64-bin`,
`grub-common`, `xorriso` and `mtools`.

```
bash experimental/i586-r2/build-scripts/assemble_i586_r2.sh pfrg-stb-i386-test.iso MANIFEST.txt NEW NEW/busybox ISO-OUT
```

It checks every reused part of the published image against its manifest, swaps in the four programs, adds the
EXPERIMENTAL labels, runs the safety checks and the CPU-instruction gate, and packs the ISO.

**The finished ISO was not rebuilt in the December 18 check.** A rebuilt ISO should contain the same programs but will
not have the same SHA-256, because packing records the time. The exact package list for this step was written from the
script and has not been tested on a clean machine.

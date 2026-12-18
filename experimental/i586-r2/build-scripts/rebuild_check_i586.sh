#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Pre-Failure Research Group LLC
# rebuild_check_i586.sh BUSYBOX_SOURCE_DIR BUSYBOX_CONFIG PFRG_SOURCE_TARBALL OUTDIR
# Rebuilds the four programs that differ from the published image and compares each with the SHA-256 recorded
# for the experimental i586-r2 image. Needs Ubuntu 24.04, root (sudo) and rustup. It installs packages, so use a
# throwaway machine. Written Dec 18, 2026 from the Nov 30, 2026 build record; the original commands were not kept.
# These commands gave the same bytes for all four programs on Dec 18, 2026 (see BUILD.md).
set -euo pipefail
export LC_ALL=C TZ=UTC
SRC=$(realpath "$1"); CFG=$(realpath "$2"); PF=$(realpath "$3"); mkdir -p "$4"; OUT=$(realpath "$4"); W=$(mktemp -d)
S=https://snapshot.ubuntu.com/ubuntu/20261201T000000Z
trap 'echo "::error title=rebuild_check_i586::stopped at line $LINENO"' ERR
echo "== 1. Toolchain: Ubuntu's archive as of Dec 1, 2026"
sudo rm -rf /etc/apt/sources.list /etc/apt/sources.list.d/*
for s in noble noble-updates noble-security; do
  echo "deb [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] $S $s main universe"; done | sudo tee /etc/apt/sources.list > /dev/null
sudo apt-get -o Acquire::Check-Valid-Until=false -o APT::Update::Error-Mode=any update -q
L=2.39-0ubuntu8.12; G=13.3.0-6ubuntu2~24.04.1
sudo apt-get install -yq --allow-downgrades libc6=$L libc-bin=$L libc6-dev=$L libc-dev-bin=$L libc6-i386=$L \
  libc6-dev-i386=$L gcc-13=$G gcc-13-multilib=$G gcc-multilib dpkg-dev make bzip2
dpkg-query -W libc6-dev-i386 gcc-13 binutils make | tee "$OUT/toolchain.txt"
echo "== 2. BusyBox 1.36.1"
dpkg-source -x "$SRC"/busybox_1.36.1-6ubuntu3.1.dsc "$W/bb"
cp "$CFG" "$W/bb/.config"
cd "$W/bb"
export SOURCE_DATE_EPOCH; SOURCE_DATE_EPOCH=$(date -ud '2026-11-30 20:57:51' +%s)   # build time printed by the image's BusyBox
(yes '' || true) | make oldconfig > /dev/null
diff <(grep -v '^# ... ... ' "$CFG") <(grep -v '^# ... ... ' .config) && echo "configuration unchanged"
make -j"$(nproc)" SKIP_STRIP=y busybox > "$OUT/busybox-build.log" 2>&1 || { tail -40 "$OUT/busybox-build.log"; exit 1; }
cp busybox "$OUT/busybox"
echo "== 3. The three Rust programs"
tar xzf "$PF" -C "$W"
rustup toolchain install 1.99.0 --profile minimal --target i586-unknown-linux-gnu
cd "$W/stb-i386-source-pfrg/stb-bridge"; unset SOURCE_DATE_EPOCH
cargo +1.99.0 test --release --target i586-unknown-linux-gnu --all-targets 2>&1 | grep -E '^test result:|FAILED|panicked'
cargo +1.99.0 build --release --target i586-unknown-linux-gnu --bin linux_bridge --bin shift_migrate --bin stb_run
cp target/i586-unknown-linux-gnu/release/{linux_bridge,shift_migrate,stb_run} "$OUT/"
echo "== 4. Compare with the image"
bad=0; cd "$OUT"
while read -r h f; do
  g=$(sha256sum "$f" | cut -d' ' -f1)
  if [ "$g" = "$h" ]; then echo "::notice title=$f::same bytes as the image ($h)"
  else bad=$((bad+1)); echo "::warning title=$f::DIFFERENT: rebuilt $g, image $h"
    echo "$f: $(stat -c %s "$f") bytes; sections (size, SHA-256):"
    readelf -SW "$f" | sed -n 's/^  \[ *[0-9]*\] \(\.[^ ]*\) .*/\1/p' | while read -r s; do
      objcopy -O binary --only-section="$s" --set-section-flags "$s"=alloc "$f" "$W/sec" 2>/dev/null || continue
      echo "  $s $(stat -c %s "$W/sec") $(sha256sum < "$W/sec" | cut -c1-16)"; rm -f "$W/sec"; done
  fi
done <<'SUMS'
70d3f7380452580365c8c3addb1511281400ce82024feda17502e196270e845e busybox
826596ed9dfa61128ac83fe8f379177b1bf9f92e704772eae2bf35b053cf2aac linux_bridge
69cc207688cc94623c60cb7c674b44057f109c42ca62383a45c95db298d74504 shift_migrate
f464a8eef2f97a3fe667326f440f03eb5653b0043716012ebab4389139169f03 stb_run
SUMS
echo "$((4-bad)) of 4 programs match the image byte for byte" | tee "$OUT/result.txt"

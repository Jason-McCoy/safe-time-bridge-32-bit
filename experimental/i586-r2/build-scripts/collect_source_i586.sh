#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Pre-Failure Research Group LLC
# collect_source_i586.sh OUTDIR - run from the repository root, on Ubuntu 24.04.
# Downloads the source of the two third-party parts that the experimental i586-r2 image does not share with the
# published i386 image, checks it, and packs stb-i586-r2-source-busybox-glibc.tar:
#   busybox 1:1.36.1-6ubuntu3.1  (/bin/busybox; files must also match build-evidence/busybox-source-sha256.txt)
#   glibc 2.39-0ubuntu8.12       (linked statically into /bin/busybox)
# apt checks each file against Ubuntu's signed index. The recorded BusyBox configuration and the rebuild script
# go into the same archive. It publishes nothing. Source for every other part is in the published i386 release.
set -euo pipefail
OUT=$(realpath -m "$1"); TOP=$PWD; D=$TOP/experimental/i586-r2; W=$(mktemp -d); mkdir -p "$OUT"
N=stb-i586-r2-source-busybox-glibc; MT='2026-12-01 00:00:00 UTC'
S=https://snapshot.ubuntu.com/ubuntu/20261201T000000Z
say() { echo "::notice title=$1::$2"; }
trap 'echo "::error title=collect_source_i586::stopped at line $LINENO"' ERR
R=$W/apt; mkdir -p "$R"/{lists/partial,cache/archives/partial,parts}; : > "$R/status"
for s in noble noble-updates noble-security; do
  echo "deb-src [signed-by=/usr/share/keyrings/ubuntu-archive-keyring.gpg] $S $s main universe"; done > "$R/list"
o=(-o Dir::Etc::sourcelist="$R/list" -o Dir::Etc::sourceparts="$R/parts" -o Dir::State::lists="$R/lists"
   -o Dir::State::status="$R/status" -o Dir::Cache="$R/cache" -o Acquire::Check-Valid-Until=false
   -o Acquire::Retries=4 -o APT::Sandbox::User=root -o APT::Update::Error-Mode=any)
apt-get "${o[@]}" update
for s in busybox=1:1.36.1-6ubuntu3.1 glibc=2.39-0ubuntu8.12; do
  p=${s%%=*}; v=${s#*=}; mkdir -p "$W/$N/$p"; cd "$W/$N/$p"
  apt-get "${o[@]}" source --only-source --download-only "$s"
  grep -qxF "Version: $v" ./*.dsc
  sed -n '/^Checksums-Sha256:/,/^[^ ]/{s/^ \([0-9a-f]\{64\}\) [0-9]* \(.*\)/\1  \2/p}' ./*.dsc > "$W/$p.sums"
  [ -s "$W/$p.sums" ]; sha256sum -c --quiet "$W/$p.sums"
  say "$p source" "$v: $(wc -l < "$W/$p.sums") files match the .dsc; index signature checked"
done
cd "$W/$N/busybox"; sha256sum -c "$D/build-evidence/busybox-source-sha256.txt"
say "busybox source" "same files as the Dec 1, 2026 build record"
echo "== Licence files inside the source, for the notices"
tar xJOf ./*.debian.tar.xz debian/copyright > "$W/bb.copyright"; tar xJOf ../glibc/*.debian.tar.xz debian/copyright > "$W/glibc.copyright"
tar xjf ./*.orig.tar.bz2 -C "$W" busybox-1.36.1/LICENSE busybox-1.36.1/archival/libarchive/bz/LICENSE
(cd "$W" && sha256sum bb.copyright glibc.copyright busybox-1.36.1/LICENSE busybox-1.36.1/archival/libarchive/bz/LICENSE)
cat "$W/bb.copyright"; echo "== end of BusyBox copyright file"
mkdir "$W/$N/build"; cp "$D/build-evidence/busybox-config.txt" "$D/build-scripts/rebuild_check_i586.sh" "$W/$N/build/"
cd "$W/$N"; find . -type f ! -name SHA256SUMS -printf '%P\0' | LC_ALL=C sort -z | xargs -0 sha256sum > SHA256SUMS
tar --format=gnu --sort=name --mtime="$MT" --owner=0 --group=0 --numeric-owner --mode='u=rwX,go=rX' \
    -cf "$OUT/$N.tar" -C "$W" "$N"
cat SHA256SUMS
say "$N.tar" "$(sha256sum < "$OUT/$N.tar" | cut -d' ' -f1), $(stat -c %s "$OUT/$N.tar") bytes"

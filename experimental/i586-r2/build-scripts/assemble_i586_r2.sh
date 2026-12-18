#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# assemble_i586_r2.sh - Path A, revision 2 (Nov 30, 2026): as assemble_i586.sh, plus one wording change on the
# results screen (Jason's choice): "Hardware clock not changed." becomes "Check the hardware clock after shutdown."
# Build the EXPERIMENTAL i586 Safe Time Bridge image from the published
# image's own parts, replacing only the three Rust programs and BusyBox. Workspace only: no push.
# Usage: assemble_i586.sh PUBLISHED_ISO MANIFEST NEWBINS_DIR NEW_BUSYBOX OUTDIR
set -euo pipefail
PUB=$1 MAN=$2 NB=$3 BB=$4 OUT=$5
HERE=$(cd "$(dirname "$0")" && pwd)
PUBSHA=d92e9f1947d5d9867aa9f4e1ce9e408a8c50caf8c66ca7b707ec91946d1d4957
rm -rf "$OUT"; mkdir -p "$OUT/ev"; W=$(mktemp -d); I="$W/iso"; R="$W/root"
echo "== 1. Published ISO is the one on record"
[ "$(sha256sum "$PUB" | cut -d' ' -f1)" = "$PUBSHA" ] || { echo "FAIL: published ISO hash differs"; exit 1; }
mkdir -p "$I" "$R"; bsdtar -xf "$PUB" -C "$I"; chmod -R u+w "$I"
(cd "$R" && gzip -dc "$I/boot/initrd.gz" | cpio -idm --quiet)
echo "== 2. Every part matches the published manifest"
n=0; while read -r h p; do
  case "$p" in vmlinuz) f="$I/boot/vmlinuz" ;; ./*) f="$R/${p#./}" ;; *) continue ;; esac
  [ "$(sha256sum "$f" | cut -d' ' -f1)" = "$h" ] || { echo "FAIL: $p differs from the manifest"; exit 1; }; n=$((n+1))
done < <(sed -n '/^-- image parts/,/^$/p' "$MAN" | grep -E '^[0-9a-f]{64}  ')
echo "   $n parts match" | tee "$OUT/ev/manifest-check.txt"
echo "== 3. Replace the three Rust programs and BusyBox (same owner and mode as the originals)"
for b in linux_bridge stb_run shift_migrate; do install -m 0755 -o 1001 -g 1001 "$NB/$b" "$R/t/$b"; done
install -m 0755 -o 1001 -g 1001 "$BB" "$R/bin/busybox"
printf '%s\n' t/linux_bridge t/stb_run t/shift_migrate bin/busybox > "$W/new.txt"
echo "== 4. Label it EXPERIMENTAL (screen titles, boot menu, volume label, README note)"
cp "$R/init" "$W/init.orig"; cp "$R/README.md" "$W/README.orig"
sed -i 's/^  echo " PFRG Safe Time Bridge - 32-bit test on this machine"$/  echo " PFRG Safe Time Bridge - 32-bit test on this machine - EXPERIMENTAL i586"/;
        s/^  echo " PFRG Safe Time Bridge - 32-bit test RESULTS"$/  echo " PFRG Safe Time Bridge - 32-bit test RESULTS - EXPERIMENTAL i586"/' "$R/init"
[ "$(grep -c 'EXPERIMENTAL i586' "$R/init")" = 2 ] || { echo "FAIL: titles not changed"; exit 1; }
sed -i 's/^  echo "Photograph this screen. Hardware clock not changed. SAFE TO POWER OFF."$/  echo "Photograph this screen. Check the hardware clock after shutdown."\n  echo "SAFE TO POWER OFF."/' "$R/init"
[ "$(grep -c 'Check the hardware clock after shutdown' "$R/init")" = 1 ] && ! grep -q "Hardware clock not changed" "$R/init" || { echo "FAIL: clock line not changed"; exit 1; }
{ cat <<'EOF'
> **EXPERIMENTAL i586 image, revision 2, not the published image.** Built 2026-11-30 in a workspace from source
> commit 46e235f with the three Rust programs rebuilt for Rust's i586 target and BusyBox rebuilt without
> SSE2. Everything else is byte-for-byte the published image's. Its aim is to run on a Pentium Pro, II
> or III (P6, CMOV, no SSE2 needed). The CPU line below describes the published image, not this one.
> Revision 2 changes one line on the results screen: it now says to check the hardware clock after
> shutdown, instead of saying the hardware clock was not changed (that line was never a measurement).
> Physical-hardware validation: none yet.

EOF
cat "$R/README.md"; } > "$W/README.md" && cp "$W/README.md" "$R/README.md"
sed -i 's/^menuentry "PFRG Safe Time Bridge 32-bit test: ALL/menuentry "EXPERIMENTAL i586 - PFRG Safe Time Bridge 32-bit test: ALL/;
        s/^menuentry "Post-2038 suite only/menuentry "EXPERIMENTAL i586 - Post-2038 suite only/;
        s/^menuentry "Live 2038 crossing only/menuentry "EXPERIMENTAL i586 - Live 2038 crossing only/' "$I/boot/grub/grub.cfg"
echo "== 5. Safety controls carried over from build_iso.sh"
for so in "$R"/t/*.so "$R"/t/stb_guard_exec; do
  [ -e "$so" ] || continue
  grep -aq "STB TEST BUILD" "$so" && { echo "FAIL: $so is a TEST build; refusing"; exit 1; }
done
E=$(grep -c '^ *linux ' "$I/boot/grub/grub.cfg"); V=$(grep -c '^ *linux .* vdso32=0' "$I/boot/grub/grub.cfg")
[ "$E" -gt 0 ] && [ "$E" = "$V" ] || { echo "FAIL: $V of $E entries have vdso32=0"; exit 1; }
echo "   real helper builds only; all $E boot entries boot with vdso32=0" | tee "$OUT/ev/safety-checks.txt"
echo "== 6. CPU-instruction gate"
python3 -I "$HERE/isa_gate.py" "$R" "$MAN" "$W/new.txt" "$OUT/ev/isa-gate.json" | tee "$OUT/ev/isa-gate.txt"
echo "== 7. Pack the initrd and the ISO"
rm -f "$I/boot/initrd.gz"
(cd "$R" && find . | cpio -o -H newc --quiet | gzip -9) > "$I/boot/initrd.gz"
grub-mkrescue -o "$OUT/pfrg-stb-i586-experimental-r2.iso" "$I" -- -volid PFRG_STB_I586X2 2>&1 | tail -3
echo "== 8. Manifest"
{ echo "PFRG Safe Time Bridge 32-bit test image - EXPERIMENTAL i586 revision 2 - manifest"
  echo "built: $(date -u '+%Y-%m-%d %H:%M:%S') UTC in a workspace (not published), Path A"
  echo "source commit 46e235f33be647c038dd51cd654fdf09d3343baf; base: published ISO sha256 $PUBSHA"
  echo "replaced: t/linux_bridge t/stb_run t/shift_migrate (Rust 1.99.0, i586-unknown-linux-gnu), bin/busybox"
  echo "changed text: init (two screen titles; results-screen clock line), README.md (note at top), boot/grub/grub.cfg (menu titles)"
  echo; echo "-- image parts (sha256)"; (cd "$I/boot" && sha256sum vmlinuz)
  (cd "$R" && find . -type f | sort | xargs sha256sum)
  echo; (cd "$I/boot" && sha256sum initrd.gz grub/grub.cfg)
  echo; (cd "$OUT" && sha256sum pfrg-stb-i586-experimental-r2.iso); } > "$OUT/MANIFEST-i586-experimental-r2.txt"
(cd "$OUT" && sha256sum pfrg-stb-i586-experimental-r2.iso > pfrg-stb-i586-experimental-r2.iso.sha256)
cp "$I/boot/grub/grub.cfg" "$OUT/ev/grub.cfg"; diff <(bsdtar -xOf "$PUB" boot/grub/grub.cfg) "$I/boot/grub/grub.cfg" > "$OUT/ev/grub.cfg.diff" || true
diff "$W/init.orig" "$R/init" > "$OUT/ev/init.diff" || true; diff "$W/README.orig" "$R/README.md" > "$OUT/ev/README.diff" || true
rm -rf "$W"
echo "BUILD OK: $OUT/pfrg-stb-i586-experimental-r2.iso"

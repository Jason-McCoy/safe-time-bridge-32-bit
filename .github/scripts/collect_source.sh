#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 Pre-Failure Research Group LLC
# collect_source.sh OUTDIR - downloads the third-party source for pfrg-stb-i386-test.iso from its
# publishers, checks it, and packs the release files listed in README.md ("Where to get the source").
#   Ubuntu, Debian: apt checks each file against the archive's signed index.
#   Alpine: each file is checked against the SHA-512 in Alpine's own recipe.
#   The four licence files must match SOURCE-SHA256SUMS.txt exactly, or the job stops.
# The archives are repacked here, so their SHA-256 can differ from an archive packed elsewhere from
# the same files. This script says so and never edits SOURCE-SHA256SUMS.txt.
set -euo pipefail
OUT=$(realpath -m "$1"); TOP=$PWD; W=$(mktemp -d); mkdir -p "$OUT"
MT='2026-10-23 15:31:30 UTC'
say() { echo "::notice title=$1::$2"; }
die() { echo "::error title=$1::$2"; exit 1; }
trap 'echo "::error title=collect_source::stopped at line $LINENO"' ERR
get() { curl -fsSL --retry 2 --retry-all-errors --connect-timeout 10 -o "$2" "$1"; }

pack() { # pack NAME: $W/NAME -> OUT/NAME.tar, same bytes on every run
  (cd "$W/$1" && find . -type f ! -name SHA256SUMS -printf '%P\0' | LC_ALL=C sort -z | xargs -0 sha256sum > SHA256SUMS)
  tar --format=gnu --sort=name --mtime="$MT" --owner=0 --group=0 --numeric-owner \
      --mode='u=rwX,go=rX' -cf "$OUT/$1.tar" -C "$W" "$1"
  say "$1" "$(wc -l < "$W/$1/SHA256SUMS") files, $(stat -c %s "$OUT/$1.tar") bytes"
}

apt_sources() { # apt_sources LABEL KEYRING DEST "deb-src line" ... -- pkg=version ...
  local l=$1 key=$2 dest=$3 r="$W/apt-$1"; shift 3
  mkdir -p "$r"/{lists/partial,cache/archives/partial,parts}; : > "$r/status"; : > "$r/list"
  while [ "$1" != -- ]; do echo "deb-src [signed-by=$key] $1" >> "$r/list"; shift; done; shift
  local o=(-o Dir::Etc::sourcelist="$r/list" -o Dir::Etc::sourceparts="$r/parts"
           -o Dir::State::lists="$r/lists" -o Dir::State::status="$r/status" -o Dir::Cache="$r/cache"
           -o Acquire::Check-Valid-Until=false -o Acquire::Retries=4 -o APT::Sandbox::User=root
           -o APT::Update::Error-Mode=any)
  apt-get "${o[@]}" update
  local s p v d
  for s in "$@"; do
    p=${s%%=*}; v=${s#*=}; d="$dest/$p"; mkdir -p "$d"
    (cd "$d" && apt-get "${o[@]}" source --only-source --download-only "$p=$v")
    grep -qxF "Version: $v" "$d"/*.dsc || die "$l" "$p is not version $v"
    # every file the .dsc names must be present and match
    (cd "$d" && sed -n '/^Checksums-Sha256:/,/^[^ ]/{s/^ \([0-9a-f]\{64\}\) [0-9]* \(.*\)/\1  \2/p}' ./*.dsc | sha256sum -c --quiet -) \
      || die "$l" "$p does not match its .dsc"
  done
  say "$l source" "$# source packages match their .dsc files; index signatures checked"
}

U=stb-i386-source-ubuntu; S=https://snapshot.ubuntu.com/ubuntu/20261015T000000Z
apt_sources Ubuntu /usr/share/keyrings/ubuntu-archive-keyring.gpg "$W/$U" \
  "$S noble main universe" "$S noble-updates main universe" "$S noble-security main universe" -- \
  grub2=2.12-1ubuntu7.3 grub2-unsigned=2.12-1ubuntu7.3 unifont=1:15.1.01-1build1 \
  glibc=2.39-0ubuntu8.9 gcc-14=14.2.0-4ubuntu2~24.04.1 gcc-13=13.3.0-6ubuntu2~24.04.1 \
  tzdata=2026c-0ubuntu0.24.04.1
pack "$U"

D=stb-i386-source-debian
apt_sources Debian /usr/share/keyrings/debian-archive-keyring.gpg "$W/$D" \
  "https://archive.debian.org/debian buster main" -- \
  acl=2.2.53-4 attr=1:2.4.48-4 coreutils=8.30-3 dash=0.5.10.2-5 gawk=1:4.2.1+dfsg-1 \
  gmp=2:6.1.2+dfsg-4+deb10u1 hiredis=0.14.0-3 jemalloc=5.1.0-3 libselinux=2.8-1 libsigsegv=2.12-2 \
  lua-bitop=1.0.2-5 lua-cjson=2.1.0+dfsg-2.1 lua5.1=5.1.5-8.1 mpfr4=4.0.2-1 \
  ncurses=6.1+20181013-2+deb10u2 pcre3=2:8.39-12 readline=7.0-5 redis=5:5.0.14-1+deb10u2
pack "$D"

aports() { # aports SHORTCOMMIT ARCHIVE PKG...
  local c a=$2 p f u n; c=$(gh api "repos/alpinelinux/aports/commits/$1" --jq .sha); shift 2
  get "https://github.com/alpinelinux/aports/archive/$c.tar.gz" "$W/aports-$c.tgz"
  mkdir -p "$W/$a"
  for p in "$@"; do
    tar xzf "$W/aports-$c.tgz" -C "$W/$a" --strip-components=2 "aports-$c/main/$p"
    echo "$p: aports commit $c, main/$p" >> "$W/$a/COMMITS.txt"
    CARCH=x86 bash -c 'cd "$1"; . ./APKBUILD >/dev/null 2>&1; printf "%s\n" $source > "$2.src"; printf "%s\n" "$sha512sums" | sed "/^[[:space:]]*$/d;s/^[[:space:]]*//" > "$2.sums"' \
      _ "$W/$a/$p" "$W/$p"
    while read -r f; do
      case $f in
        *::*) n=${f%%::*}; u=${f#*::};;
        *://*) n=${f##*/}; u=$f;;
        *) continue;;
      esac
      get "$u" "$W/$a/$p/$n" || get "https://distfiles.alpinelinux.org/distfiles/v3.22/$n" "$W/$a/$p/$n"
    done < "$W/$p.src"
    [ -s "$W/$p.sums" ] || die Alpine "$p: no SHA-512 list in the recipe"
    (cd "$W/$a/$p" && sha512sum -c --quiet "$W/$p.sums") || die Alpine "$p: SHA-512 mismatch"
    say "Alpine $p" "$(wc -l < "$W/$p.sums") files match the recipe's SHA-512 list, commit $c"
  done
}
A=stb-i386-source-alpine; aports 6a0c60d3 $A linux-lts; aports 2e97d754 $A busybox; pack $A
B=stb-i386-source-busybox-libs; aports 2e97d754 $B utmps skalibs musl; pack $B

# --- licence files: must equal the approved ones ---
approved() { grep -qxF "$(sha256sum "$1" | cut -d' ' -f1)  $2" "$TOP/SOURCE-SHA256SUMS.txt"; }
BAD=0
keep() { if approved "$1" "$2"; then cp "$1" "$OUT/$2"; say "$2" "matches the approved SHA-256"
  else BAD=1; echo "::error title=$2::got $(sha256sum "$1" | cut -c1-64), $(stat -c %s "$1") bytes; not the approved file"; fi; }

tar xJOf "$W/$A"/linux-lts/linux-6.12.tar.xz linux-6.12/LICENSES/exceptions/Linux-syscall-note > "$W/note"
keep "$W/note" Linux-syscall-note

get https://static.rust-lang.org/dist/rustc-1.99.0-x86_64-unknown-linux-gnu.tar.xz "$W/rustc.txz"
tar xJOf "$W/rustc.txz" rustc-1.99.0-x86_64-unknown-linux-gnu/rustc/share/doc/rust/COPYRIGHT.html > "$W/rust"
keep "$W/rust" Rust-COPYRIGHT-full.html

tar xOf "$W/$D"/coreutils/coreutils_8.30-3.debian.tar.xz debian/coreutils.copyright > "$W/cu" 2>/dev/null \
  || tar xOf "$W/$D"/coreutils/coreutils_8.30-3.debian.tar.xz debian/copyright > "$W/cu"
keep "$W/cu" STB-coreutils-copyright-2026-12-16.txt

# The Debian notices were first joined on a phone, one "===== folder" heading per source folder. The
# folder naming is not recorded, so try the plausible forms; only an exact SHA-256 match is accepted.
cat > "$W/join.py" <<'PY'
import glob, hashlib, itertools, os, re, subprocess, sys
src, want, out = sys.argv[1:4]
P = []
for d in sorted(glob.glob(src + '/*/')):
    t = open(glob.glob(d + '*.dsc')[0]).read()
    name, ver = (re.search(r'^%s: (.+)$' % k, t, re.M)[1] for k in ('Source', 'Version'))
    f = sorted(glob.glob(d + '*.debian.tar.*'))[0]
    P.append((name, ver, subprocess.run(['tar', 'xOf', f, 'debian/copyright'], capture_output=True, check=True).stdout))
def vers(v):
    e, _, r = v.rpartition(':')
    yield lambda e, r: r
    for c in (':', '%3a', '%3A', '_', '-', '.', '+', '~', '', '%', '__', '--', '=', ',', '@'):
        yield lambda e, r, c=c: (e + c + r) if e else r
subs = [lambda x: x, lambda x: x.replace('+', '_'), lambda x: x.replace('+', '-'), lambda x: x.replace('+', '%2B'),
        lambda x: x.replace('+', '%2b'), lambda x: re.sub(r'[^A-Za-z0-9.-]', '_', x), lambda x: re.sub(r'[^A-Za-z0-9]', '_', x),
        lambda x: re.sub(r'[^A-Za-z0-9]', '-', x), lambda x: re.sub(r'[^A-Za-z0-9._-]', '-', x)]
keys = [lambda n: n, lambda n: n.encode() + b'/', lambda n: (re.sub(r'[^a-z0-9]', '', n.lower()), n)]
forms = [None] + list(vers(''))
tried = set(); last = b''
for fv in forms:
    for sep in (['']  if fv is None else ['-', '_', '=', '@', '__', '--', '.', ' ', '+', '~', ',', '%', ':']):
        for num in ('', 'i', 's'):
            for sub in subs:
                L = []
                for n, v, c in P:
                    e, _, r = v.rpartition(':')
                    L.append((sub({'': '', 'i': 'source-', 's': 'src-'}[num] + (n if fv is None else n + sep + fv(e, r))), c))
                for k in keys:
                    b = b''.join(b'\n===== ' + n.encode() + b'\n' + c for n, c in sorted(L, key=lambda x: k(x[0])))
                    h = hashlib.sha256(b).hexdigest()
                    if h in tried: continue
                    tried.add(h); last = b
                    if h == want:
                        open(out, 'wb').write(b); print('matched after', len(tried), 'forms:', sorted(n for n, _ in L)); sys.exit()
open(out, 'wb').write(last); print('no match in', len(tried), 'forms')
PY
C=$(sed -n 's/  STB-debian-copyright-2026-12-15.txt$//p' "$TOP/SOURCE-SHA256SUMS.txt")
say "Debian notices" "$(python3 "$W/join.py" "$W/$D" "$C" "$W/cp")"
keep "$W/cp" STB-debian-copyright-2026-12-15.txt
[ $BAD = 0 ] || exit 1

(cd "$OUT" && sha256sum -- * > "$W/built" && cp "$W/built" BUILT-SHA256SUMS.txt)
while read -r h n; do
  if grep -qxF "$h  $n" SOURCE-SHA256SUMS.txt; then say "SHA-256 $n" "$h (same as approved)"
  else echo "::warning title=SHA-256 $n::$h (repacked; differs from the approved list)"; fi
done < "$W/built"

#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# isa_gate.py ROOT MANIFEST NEWLIST OUT.json
# Fails (exit 1) if any ELF in ROOT could run an instruction a Pentium III lacks without a CPU check.
#  - A file whose SHA-256 equals the published image's (MANIFEST) carries over the Phase 1 review
#    (Nov 30, 2026): it is reported, not re-judged.
#  - Every other ELF (the replaced parts, listed in NEWLIST) must have no SSE2 or newer instruction,
#    except: tzcnt anywhere (runs as bsf on a P6); glibc's CPU-picked variants, named *_sse2*, *_ssse3*,
#    *_sse4_2*, *_sse42*, *_avx*, *_fma* or an alias at the same address; and xgetbv inside glibc's
#    update_active (behind cpuid).
import hashlib, json, os, re, subprocess, sys

root, manifest, newlist, out = sys.argv[1:5]
HERE = os.path.dirname(os.path.abspath(__file__))
pub = {}
for line in open(manifest):
    m = re.match(r"^([0-9a-f]{64})  (\./\S+)$", line.strip())
    if m:
        pub[m.group(2)[2:]] = m.group(1)
new = {l.strip() for l in open(newlist) if l.strip()}
VARIANT = re.compile(r"_(sse2|ssse3|sse4_2|sse42|avx\w*|fma\w*)(_|$|\.)")
OK_KINDS = {"base", "x87", "MMX", "P6", "SSE", "NEWER(tzcnt)"}


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def variant_addrs(p):
    addrs = set()
    r = subprocess.run(["nm", p], capture_output=True, text=True).stdout
    for l in r.splitlines():
        f = l.split()
        if len(f) == 3 and VARIANT.search(f[2]):
            addrs.add(f[0])
    alias = {}
    for l in r.splitlines():
        f = l.split()
        if len(f) == 3 and f[0] in addrs:
            alias[f[2]] = True
    return alias


report, bad = {}, []
for dp, dn, fn in os.walk(root):
    for f in sorted(fn):
        p = os.path.join(dp, f)
        if os.path.islink(p) or not os.path.isfile(p):
            continue
        with open(p, "rb") as fh:
            if fh.read(4) != b"\x7fELF":
                continue
        rel = os.path.relpath(p, root)
        h = sha(p)
        a = json.loads(subprocess.run([sys.executable, "-I", os.path.join(HERE, "isa_audit.py"), p],
                                      capture_output=True, text=True, check=True).stdout)[p]
        entry = {"sha256": h, "counts": a["counts"]}
        if rel in new:
            entry["status"] = "replaced part: judged"
            aliases = variant_addrs(p)
            viol = {}
            for func, kinds in a["bad_funcs"].items():
                for k, n in kinds.items():
                    if k in OK_KINDS:
                        continue
                    if k == "NEWER(xgetbv)" and func.startswith("update_active"):
                        continue
                    if VARIANT.search(func) or func in aliases:
                        continue
                    viol.setdefault(func, {})[k] = n
            entry["violations"] = viol
            if viol:
                bad.append(rel)
        elif pub.get(rel) == h:
            entry["status"] = "same bytes as published: Phase 1 review carries over"
        else:
            entry["status"] = "CHANGED but not listed as replaced"
            bad.append(rel)
        report[rel] = entry
for rel in new:
    if rel not in report:
        bad.append(rel + " (listed as replaced but missing or not ELF)")
json.dump({"ok": not bad, "failures": bad, "files": report}, open(out, "w"), indent=1)
print("ISA gate:", "PASS" if not bad else "FAIL " + ", ".join(bad), f"({len(report)} ELF files)")
sys.exit(1 if bad else 0)

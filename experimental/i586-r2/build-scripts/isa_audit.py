#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-only
# Classify every instruction in an i386 ELF by the oldest CPU family that can run it,
# with a focus on what a Pentium III (P6 + SSE, no SSE2) cannot execute.
import re, subprocess, sys, json, collections
XMM = re.compile(r'\bxmm\d+\b'); MM = re.compile(r'\bmm\d+\b'); YMM = re.compile(r'\b[yz]mm\d+\b')
SSE3 = {'fisttp','lddqu','addsubps','addsubpd','haddps','haddpd','hsubps','hsubpd','movddup','movshdup','movsldup','monitor','mwait'}
SSSE3 = {'pshufb','phaddw','phaddd','phaddsw','phsubw','phsubd','phsubsw','pmaddubsw','pmulhrsw','palignr','psignb','psignw','psignd','pabsb','pabsw','pabsd'}
SSE4 = {'pblendw','pblendvb','blendps','blendpd','blendvps','blendvpd','ptest','pminsb','pminsd','pminuw','pminud','pmaxsb','pmaxsd','pmaxuw','pmaxud','pextrb','pextrd','pinsrb','pinsrd','roundss','roundsd','roundps','roundpd','dpps','dppd','pcmpeqq','packusdw','movntdqa','insertps','extractps','mpsadbw','phminposuw','pmulld','pmuldq','pcmpestri','pcmpestrm','pcmpistri','pcmpistrm','pcmpgtq','crc32'} | {p+x for p in ('pmovzx','pmovsx') for x in ('bw','bd','bq','wd','wq','dq')}
OTHER_NEW = {'popcnt','lzcnt','tzcnt','movbe','rdrand','rdseed','xgetbv','xsave','xsavec','xsaveopt','xrstor','rdtscp','andn','blsr','blsi','blsmsk','bzhi','pdep','pext','shlx','shrx','sarx','rorx','mulx','adcx','adox','aesenc','aesenclast','aesdec','aesdeclast','aeskeygenassist','aesimc','pclmulqdq','sha1rnds4','sha256rnds2','cmpxchg16b','sysret','swapgs'}
SSE2_NOREG = {'lfence','mfence','clflush','movnti','maskmovdqu','movntdq','movntpd','movq2dq','movdq2q','pause_never'}
SSE2_MM = {'paddq','psubq','pmuludq','cvtpi2pd','cvtpd2pi','cvttpd2pi'}
SSE1_MM = {'pavgb','pavgw','pextrw','pinsrw','pmaxsw','pmaxub','pminsw','pminub','pmovmskb','pmulhuw','psadbw','pshufw','maskmovq','movntq','cvtpi2ps','cvtps2pi','cvttps2pi'}
SSE1_NOREG = {'sfence','ldmxcsr','stmxcsr','prefetchnta','prefetcht0','prefetcht1','prefetcht2','movntps'}
P6 = re.compile(r'^(cmov\w+|fcmov\w+|fcomi|fcomip|fucomi|fucomip|sysenter|sysexit|rdpmc|ud2)$')
def classify(mn, ops):
    if mn.startswith('rep') or mn.startswith('lock') or mn in ('bnd','notrack','ds','cs','data16','addr16'):
        return None
    if YMM.search(ops) or (mn.startswith('v') and XMM.search(ops)) or mn.startswith('k') and 'k' in ops[:2]:
        return 'AVX'
    if mn in SSE3: return 'SSE3'
    if mn in SSSE3: return 'SSSE3'
    if mn in SSE4: return 'SSE4'
    if mn in OTHER_NEW: return 'NEWER(' + mn + ')'
    if mn in SSE2_NOREG: return 'SSE2'
    if mn in SSE2_MM: return 'SSE2'
    if XMM.search(ops):
        base = mn
        if base in ('movd','movq','movdqa','movdqu','pshufd','pshufhw','pshuflw','pslldq','psrldq','punpcklqdq','punpckhqdq'): return 'SSE2'
        if base.startswith('p'): return 'SSE2'   # integer SIMD on xmm = SSE2
        if base.startswith('cvt'):
            if base in ('cvtsi2ss','cvtss2si','cvttss2si','cvtpi2ps','cvtps2pi','cvttps2pi'): return 'SSE'
            return 'SSE2'
        if base.endswith('pd') or base.endswith('sd'): return 'SSE2'
        if base in ('movhpd','movlpd','movmskpd','unpcklpd','unpckhpd','shufpd','comisd','ucomisd','sqrtsd','sqrtpd','movupd','movapd','andpd','andnpd','orpd','xorpd'): return 'SSE2'
        return 'SSE'
    if mn in SSE1_MM and MM.search(ops): return 'SSE'
    if mn in SSE1_NOREG: return 'SSE'
    if MM.search(ops) or mn == 'emms': return 'MMX'
    if P6.match(mn) or (mn in ('nop','nopl','nopw') and ops) or mn == 'endbr32': return 'P6'
    if mn.startswith('f') : return 'x87'
    return 'base'
BAD = lambda c: c in ('SSE2','SSE3','SSSE3','SSE4','AVX') or c.startswith('NEWER')
def audit(path):
    out = subprocess.run(['objdump','-d','-M','intel','--no-show-raw-insn','-w',path],capture_output=True,text=True).stdout
    func = '?'; counts = collections.Counter(); funcs = collections.defaultdict(collections.Counter); samples = {}
    for line in out.splitlines():
        m = re.match(r'^[0-9a-f]+ <(.+)>:$', line)
        if m: func = m.group(1); continue
        m = re.match(r'^\s*([0-9a-f]+):\s+(\S+)\s*(.*)$', line)
        if not m: continue
        addr, mn, ops = m.groups()
        if mn in ('rep','repz','repnz','lock','bnd','notrack','data16','ds','cs','addr16') and ops:
            parts = ops.split(None,1); mn = parts[0]; ops = parts[1] if len(parts)>1 else ''
        if mn == '(bad)': c = 'BAD-DECODE'
        else: c = classify(mn, ops)
        if c is None: continue
        counts[c] += 1
        if BAD(c):
            funcs[func][c] += 1
            samples.setdefault(func, f'{addr}: {mn} {ops}'.strip())
    return counts, funcs, samples
if __name__ == '__main__':
    res = {}
    for p in sys.argv[1:]:
        c, f, s = audit(p)
        res[p] = {'counts': dict(c), 'bad_total': sum(v for k,v in c.items() if BAD(k)),
                  'bad_funcs': {k: dict(v) for k,v in f.items()}, 'samples': s}
    json.dump(res, sys.stdout, indent=1)

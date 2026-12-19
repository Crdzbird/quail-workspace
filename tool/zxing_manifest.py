# SPDX-License-Identifier: Apache-2.0
# Prints the per-format zxing-cpp source manifest as JSON.
# Usage: python3 -I tool/zxing_manifest.py <zxing-cpp checkout> <work dir>
import json, os, subprocess, sys
src = os.path.realpath(sys.argv[1]); work = sys.argv[2]
fmts = ['QRCODE','1D','AZTEC','DATAMATRIX','MAXICODE','PDF417']
def files(on):
    b = os.path.join(work, 'b_' + on)
    args = ['cmake','-S',src,'-B',b,'-G','Ninja','-DZXING_WRITERS=OFF','-DZXING_C_API=OFF','-DZXING_EXAMPLES=OFF','-DCMAKE_EXPORT_COMPILE_COMMANDS=ON']
    args += ['-DZXING_ENABLE_%s=%s' % (f, 'ON' if f == on else 'OFF') for f in fmts]
    subprocess.run(args, check=True, capture_output=True)
    d = json.load(open(os.path.join(b, 'compile_commands.json')))
    out = set()
    for x in d:
        p = os.path.realpath(x['file'])
        if p.startswith(src + '/'):
            out.add(p[len(src) + 1:].replace('core/src/', ''))
    return out
sets = {f: files(f) for f in fmts}
common = set.intersection(*sets.values())
def git(*args):
    return subprocess.run(['git','-C',src,*args], check=True, capture_output=True, text=True).stdout.strip()
res = {'zxing_cpp': git('describe','--tags','--exact-match'), 'commit': git('rev-parse','HEAD'), 'common': sorted(common)}
res['formats'] = {f.lower(): sorted(sets[f] - common) for f in fmts}
print(json.dumps(res, indent=2))

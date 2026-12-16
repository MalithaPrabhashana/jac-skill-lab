#!/usr/bin/env python3
"""Counts for the two targets of round 2, over a build's own .jac source (server side and pages alike, archwire and tests left out).
  stored ids : fields named *_id / *_ids / *_key(s) of type str or list[str] declared in a node or obj (a thing pointing at another by id)
  filters    : edge references that filter by a field, [... [?:T, field == x]] or [?field == x]
  scan loops : a `for x in <edge reference or helper>` whose next line is `if x.<field> == ...` (find one by looping)
Usage: tools/score_ids_filters.py runs/<round>/<build> ..."""
import os, re, sys
SKIP = {'node_modules', '.jac', '.tools', 'dist', 'eco', '.git'}
def score(d):
    ids = []; filt = []; scans = []
    for r, ds, fs in os.walk(os.path.join(d, 'app')):
        ds[:] = [x for x in ds if x not in SKIP]
        for f in fs:
            if not f.endswith('.jac') or f == 'archwire.jac' or '.test.' in f: continue
            p = os.path.join(r, f); rel = os.path.relpath(p, os.path.join(d, 'app')); L = open(p, errors='replace').read().split('\n')
            for i, l in enumerate(L):
                if re.search(r'^\s*(has\s+)?\w+_(ids?|keys?)\s*:\s*(str|list\[str\])', l) and not re.search(r'^\s*(def|can)\b', l): ids.append(f'{rel}:{i+1}: {l.strip()[:60]}')
                if re.search(r'\[\?:?\w*,\s*\w+\s*(==|!=|>|<| in )', l) or re.search(r'\[\?\w+\s*(==|!=|>|<)', l): filt.append(f'{rel}:{i+1}: {l.strip()[:80]}')
                if re.search(r'^\s*for (\w+) in ', l) and i + 1 < len(L):
                    v = re.search(r'^\s*for (\w+) in ', l).group(1)
                    if re.search(r'^\s*if\s+(jid\(' + v + r'\)|' + v + r'\.\w+)\s*==', L[i+1]): scans.append(f'{rel}:{i+1}: {l.strip()[:50]} / {L[i+1].strip()[:40]}')
    return ids, filt, scans
if __name__ == '__main__':
    v = '-v' in sys.argv
    for d in [a for a in sys.argv[1:] if a != '-v']:
        ids, filt, scans = score(d)
        print(f"{d.split('studygraph-')[-1]:8} stored ids {len(ids):2}   filters {len(filt):2}   scan loops {len(scans):2}")
        if v:
            for t, xs in (('id', ids), ('filter', filt), ('scan', scans)):
                for x in xs: print('     ', t, x)

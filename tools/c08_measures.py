"""Cycle 08 before/after measures, counted the same way in every build.
   python3 tools/c08_measures.py runs/<round>/<build> ...    prints one JSON row per build
Measures (all from Bash commands in stream.jsonl, plus the finished app/):
- hunt: plugin builds. Tool calls from the first that mentions a contract to the first that reads
  a contract.jac (cat/sed/head/less, or the Read tool).
- files_ver: the interface_ver the files plugin(s) declare in their jac.toml.
- hosts_reads: desktop builds. docs lookups of hosts/webwindow/server/data before the first
  written file that uses webwindow.
- store: what the desktop app keeps its data in (sqlite3, json, graph).
- persist_cmds: game builds. Commands about keeping data across a page load.
- dev_restarts: game builds. kills followed by a new `dev page`.
- reloads: `browse reload` commands.
- main_entry: whether main.jac uses `with entry:__main__`.
"""
import json, re, sys, os, glob

READ_CONTRACT = re.compile(r'(?s)^(?!.*\bfind\b).*contract\.jac.*(?:\bcat\b|sed -n|\bhead\b|\bless\b)|^(?!.*\bfind\b).*(?:\bcat\b|sed -n|\bhead\b|\bless\b).*contract\.jac')
HOSTS = re.compile(r'(docs\s+(apps/)?(hosts|server|data)\b|library/webwindow|docs\s+webwindow|apps/(hosts|server|data)\.md)')
PERSIST = re.compile(r'localStorage|persist|kept between|indexedDB|program_files|saves?/', re.I)

def commands(d):
    out = []
    for line in open(os.path.join(d, 'stream.jsonl')):
        try:
            r = json.loads(line)
        except Exception:
            continue
        if r.get('type') != 'assistant':
            continue
        for x in r['message']['content']:
            if x.get('type') != 'tool_use':
                continue
            i = x.get('input', {})
            if x['name'] == 'Bash':
                out.append(('bash', i.get('command', '')))
            elif x['name'] in ('Write', 'Edit'):
                out.append(('write', str(i.get('file_path', '')) + '\n' + str(i.get('content', i.get('new_string', '')))))
            elif x['name'] == 'Read':
                out.append(('read', str(i.get('file_path', ''))))
    return out

def row(d):
    cs = commands(d)
    app = os.path.join(d, 'app')
    r = {'build': os.path.basename(d), 'tool_calls': len(cs)}
    # plugin
    start = next((i for i, (k, c) in enumerate(cs) if 'contract' in c), None)
    end = next((i for i, (k, c) in enumerate(cs) if (k == 'read' and c.endswith('contract.jac'))
                or (k == 'bash' and READ_CONTRACT.search(c))), None)
    hunt = None if start is None else (end - start if end is not None else f'{len(cs) - start} (never read a contract.jac)')
    r['hunt'] = hunt
    vers = []
    for t in glob.glob(f'{app}/**/jac.toml', recursive=True):
        s = open(t).read()
        if re.search(r'fills\s*=\s*"files"|\[plugin\][^\[]*files', s):
            m = re.search(r'interface_ver\s*=\s*(\d+)', s)
            vers.append(m[1] if m else '-')
    r['files_ver'] = vers
    # desktop
    n = 0
    for kind, c in cs:
        if kind == 'write' and 'webwindow' in c:
            break
        if HOSTS.search(c):
            n += 1
    r['hosts_reads'] = n
    src = ''
    for f in glob.glob(f'{app}/**/*.jac', recursive=True):
        if '/.jac/' in f or f.endswith('archwire.jac'):
            continue
        src += open(f, errors='replace').read()
    r['store'] = [k for k, p in (('sqlite3', r'import\s+sqlite3|from sqlite3'), ('json', r'import\s+json|json\.dumps'),
                                  ('graph', r'(?m)\+\+>|<\+\+|^\s*node\s+\w+')) if re.search(p, src)]
    # game
    r['persist_cmds'] = sum(1 for k, c in cs if k in ('bash', 'write') and PERSIST.search(c))
    r['dev_restarts'] = sum(1 for k, c in cs if k == 'bash' and re.search(r'\bkill\b', c) and 'dev page' in c) + \
        sum(1 for i, (k, c) in enumerate(cs) if k == 'bash' and re.search(r'\bkill\b', c) and any('dev page' in c2 for _, c2 in cs[i + 1:i + 3]))
    r['reloads'] = sum(1 for k, c in cs if k == 'bash' and 'browse reload' in c)
    mains = glob.glob(f'{app}/**/main.jac', recursive=True)
    r['main_entry'] = ['__main__' if 'entry:__main__' in open(m).read() else 'plain' for m in mains if '/.jac/' not in m]
    return r

for d in sys.argv[1:]:
    print(json.dumps(row(d.rstrip('/'))))

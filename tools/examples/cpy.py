import json,os,re,subprocess,shutil,concurrent.futures as cf
E='/private/tmp/claude-501/s/974061203881/scratchpad/ex'
res=json.load(open(f'{E}/out/results2.json'))
sel=[x for x in res if x['mark'] and re.search(r'cpython',x['mark'])]
def one(x):
    k=x['k']; d=f'{E}/cp/b{k}'; shutil.rmtree(d,ignore_errors=True); shutil.copytree(f'{E}/cproj/t',d,ignore=shutil.ignore_patterns('.jac','.git','dist','impl'))
    src=open(f'{E}/out/b{k}/main.jac').read()
    if not src.lstrip().startswith('"""'): src='"""Under test."""\n\n'+src
    open(f'{d}/main.jac','w').write(src)
    r=subprocess.run(['neojac','check'],cwd=d,capture_output=True,text=True,timeout=300)
    out=r.stdout+r.stderr
    errs=[(c,m) for c,m in re.findall(r'(?:error|warning)\[([EW]\d{4})\]: ([^\n]*)',out) if c not in ('W3055','W2083')]
    run=''
    if not errs and 'with entry' in src:
        subprocess.run(['neojac','fmt','--fix','.'],cwd=d,capture_output=True,text=True)
        try:
            q=subprocess.run(['neojac','run','t'],cwd=d,capture_output=True,text=True,timeout=120)
            if q.returncode!=0: q=subprocess.run(['neojac','run','t'],cwd=d,capture_output=True,text=True,timeout=120)
            run=('ok: ' if q.returncode==0 else f'rc{q.returncode}: ')+(q.stdout+q.stderr)[-300:]
        except subprocess.TimeoutExpired: run='timeout'
    return dict(page=x['page'],line=x['line'],errs=errs,run=run)
with cf.ThreadPoolExecutor(1) as ex: rs=list(ex.map(one,sel))
json.dump(rs,open(f'{E}/cpy.json','w'),indent=1)
print(len(rs),'cpython blocks;',sum(1 for r in rs if not r['errs']),'check clean')
for r in rs:
    if r['errs'] or (r['run'] and not r['run'].startswith('ok')): print(f"{r['page']}:{r['line']}", ' | '.join(f'{c}: {m[:90]}' for c,m in r['errs'][:2]), r['run'][:200].replace('\n',' / '))

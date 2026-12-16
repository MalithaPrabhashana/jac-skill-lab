import json,os,re,subprocess,shutil,concurrent.futures as cf
E='/private/tmp/claude-501/s/974061203881/scratchpad/ex'
res=json.load(open(f'{E}/out/results2.json'))
sel=[x for x in res if x['mark'] and re.search(r'browser space|a component|a page is',x['mark'])]
def one(x):
    k=x['k']; d=f'{E}/bp/b{k}'; shutil.rmtree(d,ignore_errors=True); shutil.copytree(f'{E}/bproj/t',d,ignore=shutil.ignore_patterns('.jac','pages','.git'))
    src=open(f'{E}/out/b{k}/main.jac').read()
    if not src.lstrip().startswith('"""'): src='"""A page under test."""\n\n'+src
    os.makedirs(f'{d}/pages',exist_ok=True); open(f'{d}/pages/p{k}.jac','w').write(src)
    aw=open(f'{d}/archwire.jac').read().replace('pages.layout',f'pages.p{k}'); open(f'{d}/archwire.jac','w').write(aw)
    open(f'{d}/main.jac','w').write('"""Server."""\n\ndef:pub hello -> str { return "hi"; }\n')
    open(f'{d}/web.jac','w').write('"""Entry."""\n\ndef start { }\n')
    r=subprocess.run(['neojac','check'],cwd=d,capture_output=True,text=True,timeout=300)
    out=r.stdout+r.stderr
    errs=[m for m in re.findall(r'(\S+?):\d+:\d+: (?:error|warning)\[([EW]\d{4})\]: ([^\n]*)',out) if f'p{k}.jac' in m[0]]
    return dict(page=x['page'],line=x['line'],errs=errs)
with cf.ThreadPoolExecutor(4) as ex: rs=list(ex.map(one,sel))
json.dump(rs,open(f'{E}/browser.json','w'),indent=1)
print(len(rs),'browser blocks;',sum(1 for r in rs if not r['errs']),'clean')
for r in rs:
    if r['errs']: print(f"{r['page']}:{r['line']}", ' | '.join(f'{c}: {m[:90]}' for _,c,m in r['errs'][:2]))

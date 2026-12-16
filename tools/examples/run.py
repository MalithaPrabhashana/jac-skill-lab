import os,re,sys,json,subprocess,collections,concurrent.futures as cf
DOCS=sys.argv[1]; OUT=sys.argv[2]; os.makedirs(OUT,exist_ok=True)
blocks=[]
for dp,_,fs in os.walk(DOCS):
    for f in fs:
        if not f.endswith('.md'): continue
        p=os.path.join(dp,f); lines=open(p).read().split('\n'); i=0
        while i<len(lines):
            if lines[i].strip()=='```jac':
                j=i+1
                while j<len(lines) and lines[j].strip()!='```': j+=1
                blocks.append((os.path.relpath(p,DOCS),i+1,'\n'.join(lines[i+1:j]))); i=j
            i+=1
def want(src):
    m=re.match(r'\s*# expect:\s*(.*)',src)
    if not m: return None
    c=collections.Counter()
    for part in m.group(1).split(','):
        mm=re.match(r'\s*([EW]\d{4})(?:\s*x(\d+))?',part)
        if mm: c[mm.group(1)]+=int(mm.group(2) or 1)
    return c
def run(k):
    page,line,src=blocks[k]
    d=os.path.join(OUT,f'b{k}'); os.makedirs(d,exist_ok=True)
    open(os.path.join(d,'main.jac'),'w').write(src+'\n')
    try: r=subprocess.run(['neojac','check','main.jac'],cwd=d,capture_output=True,text=True,timeout=120)
    except subprocess.TimeoutExpired: return dict(k=k,page=page,line=line,status='timeout')
    out=r.stdout+r.stderr
    got=collections.Counter(re.findall(r'(?:error|warning)\[([EW]\d{4})\]',out))
    w=want(src)
    if w is None: status='clean' if not got and r.returncode==0 else 'fails'
    else: status='as-expected' if got==w else 'expect-mismatch'
    return dict(k=k,page=page,line=line,status=status,got=dict(got),want=dict(w or {}),rc=r.returncode,out=out[:1500],multi=bool(re.search(r'^# [\w/.-]+\.jac\s*$',src,re.M)))
with cf.ThreadPoolExecutor(6) as ex: res=list(ex.map(run,range(len(blocks))))
json.dump(res,open(os.path.join(OUT,'results.json'),'w'),indent=1)
print(len(res),collections.Counter(r['status'] for r in res))

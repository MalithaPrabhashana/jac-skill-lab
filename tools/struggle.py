"""Where a build struggled: compiler errors it hit, docs it looked up again, files it rewrote.
   python3 tools/struggle.py runs/<round>/<build> ...      writes nothing; prints JSON to stdout
Rules of the count:
- A diagnostic counts only when the command that printed it ran neojac check/build/run/test/fmt/dev
  and did not also print docs or skills (those pages hold example diagnostics).
- "shown" counts every time a diagnostic was printed. "distinct" counts one per (file, code, message).
"""
import json,re,sys,os,collections
DOCS=re.compile(r'neojac\s+(docs|skills)|\b(docs|skills)\b\s|/docs/|/skills/|\$D\b|\$S/docs|docs --path')
RUNS=re.compile(r'(?:neojac|\$N|\$NJ|\$NEOJAC|tools/neojac|bin/neojac|\bnj)\S*\s+(check|build|run|test|fmt|dev)\b')
DIAG=re.compile(r'(?m)^\s*(\S+?):(\d+):(\d+): (error|warning)\[([EW]\d{4})\]: (.*)$')
res={}
for d in sys.argv[1:]:
    ids={};order=[]
    st=dict(turns=0,bash=0,runs=0,runs_failed=0,shown=0,distinct=0,mixed_skipped=0)
    codes=collections.Counter();dist=set();samples={};docs=collections.Counter();search=0;writes=collections.Counter();firsterr=None;n=0
    for line in open(d+'/stream.jsonl'):
        try:r=json.loads(line)
        except:continue
        if r.get('type')=='assistant':
            st['turns']+=1
            for x in r['message']['content']:
                if x.get('type')!='tool_use':continue
                i=x.get('input',{})
                if x['name']=='Bash':
                    c=i.get('command','');ids[x['id']]=c;st['bash']+=1
                    for m in re.finditer(r'(?:neojac|\$\w+|\"\$\w+\"|\bnj|\bn)\s+docs\s+(?!--)(search\s+)?([\w/.\-]+)',c):
                        if m[1]: search+=1
                        else: docs[m[2]]+=1
                    for m in re.finditer(r'docs/((?:\w+/)+[\w\-]+)\.md',c): docs[m[1]]+=1
                    for m in re.finditer(r'(?:cat|tee)\s*>+\s*"?([\w./\-]+\.jac)|>\s*"?([\w./\-]+\.jac)"?\s*<<',c): writes[os.path.basename(m[1] or m[2])]+=1
                    for m in re.finditer(r'sed -i[^|;&]*?([\w./\-]+\.jac)',c): writes[os.path.basename(m[1])]+=1
                elif x['name'] in('Write','Edit') and str(i.get('file_path','')).endswith('.jac'): writes[os.path.basename(i['file_path'])]+=1
        if r.get('type')=='user':
            for x in r['message']['content']:
                if not(isinstance(x,dict) and x.get('type')=='tool_result' and x.get('tool_use_id') in ids):continue
                c=ids[x['tool_use_id']]
                if not RUNS.search(c):continue
                out=x.get('content');out=out if isinstance(out,str) else ' '.join(y.get('text','') for y in out if isinstance(y,dict))
                found=DIAG.findall(out)
                if DOCS.search(c):
                    if found: st['mixed_skipped']+=1
                    continue
                st['runs']+=1
                if found: st['runs_failed']+=1
                for f,l,col,kind,code,m in found:
                    codes[code]+=1;st['shown']+=1
                    k=(os.path.basename(f),code,re.sub(r"'[^']*'","'_'",m)[:80])
                    if k not in dist: dist.add(k);samples.setdefault(code,m[:140])
    st['distinct']=len(dist)
    dc=collections.Counter(k[1] for k in dist)
    res[d]=dict(stats=st,details=sorted(set((k[1],k[0],k[2]) for k in dist)),codes_shown=dict(codes),codes_distinct=dict(dc),samples=samples,docs_lookups=dict(docs),docs_searches=search,jac_file_writes=dict(writes))
json.dump(res,sys.stdout,indent=1)

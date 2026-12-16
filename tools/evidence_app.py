"""Countable idiom evidence for a served app build (modules in subfolders).
   python3 tools/evidence_app.py runs/<round>/<build> ..."""
import re,glob,sys,os,json
for d in sys.argv[1:]:
    a=d.rstrip('/')+'/app'
    allf=[f for f in glob.glob(a+'/**/*.jac',recursive=True) if not re.search(r'/(dist|\.jac|eco|node_modules|\.tools|\.neojac)/',f) and os.path.isfile(f)]
    srv=[f for f in allf if not re.search(r'/(ui|pages|site|components)/|/web\.jac$|archwire|/tests?/|\.test\.jac$|_test\.jac$',f)]
    tst=[f for f in allf if re.search(r'/tests?/|\.test\.jac$|_test\.jac$',f)]
    T={f:open(f).read() for f in allf}; t='\n'.join(T[f] for f in srv)
    cost=turns=mins=None
    for line in open(d+'/stream.jsonl'):
        try:r=json.loads(line)
        except:continue
        if r.get('type')=='result': cost=r.get('total_cost_usd');turns=r.get('num_turns');mins=r.get('duration_ms',0)/60000
    print('#####',d,'| $%.2f %s turns %.0f min'%(cost or 0,turns,mins or 0),'| files',len(allf),'server',len(srv),'lines',t.count('\n'),'| test blocks',sum(len(re.findall(r'(?m)^\s*test ',T[f])) for f in tst))
    for f in srv:
        for m in re.finditer(r'(?ms)^(node|edge|walker)(?::\w+)?\s+(\w+)([^{]*)\{(.*?)^\}',T[f]):
            for part in re.finditer(r'(?:^|\} )(node|edge|walker)?\s*(\w+)?([^{}]*)\{?\s*(has [^}]*)?',m[0]): pass
    for kind in('node','edge','walker'):
        print(' ',kind+'s:',re.findall(r'(?m)^'+kind+r'(?::\w+)?\s+(\w+)',t))
    nodes=re.findall(r'(?ms)^node\s+(\w+)[^{]*\{(.*?)^\}',t)
    print('  id-like fields on nodes:',[n+'.'+x for n,b in nodes for x in re.findall(r'(\w*(?:_ids?|_jid|_keys?)\b|sources)\s*:\s*(?:list|dict|set|str)',b)])
    objs=dict(re.findall(r'(?ms)^obj\s+(\w+)[^{]*\{(.*?)^\}',t))
    st=[]
    for n,b in nodes:
        for o,ob in objs.items():
            if re.search(r'\b'+o+r'\b',b):
                ids=re.findall(r'\w*(?:_ids?|_jid)\b',ob)
                if ids: st.append(f'{n}>{o}:{ids}')
    print('  ids inside objects stored on nodes:',st)
    print('  '+'  '.join(f'{k}={len(re.findall(p,t))}' for k,p in [('plain ++>',r'\+\+>'),('typed +>:',r'\+>:'),('edge refs',r'\[[^\]\n]*(->:|<-:|-->|<--)'),('back refs',r'\[[^\]\n]*(<-:|<--)'),('spawn',r'\bspawn\b'),('by llm',r'\bby\s+llm'),('sem',r'(?m)^\s*sem '),('jobj',r'\bjobj\('),('jid(x)==',r'jid\(\w+\)\s*==|==\s*jid\('),('impl',r'(?m)^impl '),('class',r'(?m)^class '),('json.loads',r'json\.loads'),('comments',r'(?m)^\s*#')]))
    aw=open(a+'/archwire.jac').read(); print('  layers:',re.findall(r'layer (\w+)',aw),'| rules',len(re.findall(r'(?m)^\s*edge ',aw)))

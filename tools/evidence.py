"""Print the countable evidence for the idiom rules, one build per block.
   python3 tools/evidence.py runs/<round>/<build>/app ..."""
import re,sys,os,glob
P=[('plain ++>',r'\+\+>'),('typed +>:',r'\+>:'),('edge refs',r'\[[^\]\n]*(->:|<-:|-->|<--)'),('visit',r'(?m)^\s*visit\b'),('spawn',r'\bspawn\b'),
   ('disengage',r'\bdisengage\b'),('abilities',r'(?m)^\s*can \w+ with'),('exit abilities',r'with \w+ exit'),('seen/jid',r'\bseen\b|\bjid\('),('root',r'\broot\b'),
   ('isinstance',r'isinstance\('),('kind ==',r'kind\s*=='),('while',r'(?m)^\s*while '),('.pop(',r'\.pop\('),('queue/stack words',r'\b(queue|stack|frontier|todo)\b'),
   ('glob',r'(?m)^\s*glob '),('any',r':\s*any\b|\[any\]|, any\]'),('comments',r'(?m)^\s*#'),('class',r'(?m)^\s*class '),('argparse',r'argparse'),('dict[str, any]',r'dict\[str, any\]')]
for app in sys.argv[1:]:
    fs=[f for f in glob.glob(app+'/*.jac')+glob.glob(app+'/impl/*.jac') if not f.endswith('archwire.jac')]
    ts=glob.glob(app+'/test*/*.jac')
    a='\n'.join(open(f).read() for f in fs); t='\n'.join(open(f).read() for f in ts)
    print('#####',app.split('/runs/')[-1], '| files',len(fs),'lines',a.count('\n'),'| test files',len(ts),'test blocks',len(re.findall(r'(?m)^\s*test ',t)))
    print('  '+'  '.join(f'{k}={len(re.findall(p,a))}' for k,p in P))
    print('  imports:',sorted(set(re.findall(r'(?m)^import (?:from )?([\w.]+)',a))))
    ids=re.findall(r'(?ms)^node\s+(\w+)[^{]*\{(.*?)^\}',a)
    print('  id-like node fields:',[n+'.'+m for n,b in ids for m in re.findall(r'(\w*(?:_ids?|_names?|_keys?)\b|waits\w*|members|helpers|lead\w*)\s*:\s*(?:list|dict|set|str)',b)])

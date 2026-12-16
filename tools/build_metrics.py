#!/usr/bin/env python3
"""Per build: cost, minutes, tool calls, bytes of skills and docs read, failed diagnostics by kind, tokens.
Usage: tools/build_metrics.py runs/<round>/<build> ..."""
import json, re, sys, os, collections
CMD = re.compile(r'(?:neojac|\$\{?\w+\}?)\s+(skills|docs)\s+([A-Za-z][\w/.-]*)')
WIRE = {'E2346', 'E1098', 'E2018', 'E1146', 'E2099'}
def one(d):
    f = os.path.join(d, 'stream.jsonl'); uses = {}; calls = 0; read = collections.Counter(); diag = collections.Counter(); cost = 0; usage = collections.Counter()
    for l in open(f):
        try: x = json.loads(l)
        except Exception: continue
        if x.get('type') == 'assistant':
            u = x['message'].get('usage', {}); usage['out'] += u.get('output_tokens', 0)
            for b in x['message']['content']:
                if b.get('type') == 'tool_use':
                    calls += 1
                    c = b['input'].get('command', '') if b['name'] == 'Bash' else ''
                    m = CMD.findall(c)
                    if m: uses[b['id']] = [k for k, p in m if p not in ('search', 'section', 'install', 'list') and not p.startswith('-')]
        elif x.get('type') == 'user' and isinstance(x.get('message', {}).get('content'), list):
            for b in x['message']['content']:
                if b.get('type') != 'tool_result': continue
                t = b['content'] if isinstance(b['content'], str) else json.dumps(b['content'])
                if b['tool_use_id'] in uses and uses[b['tool_use_id']]:
                    for k in uses[b['tool_use_id']]: read[k] += len(t) // len(uses[b['tool_use_id']])
                else:
                    for code in re.findall(r'(?<![`\w])error\[(E\d{4}|W\d{4})\]', t): diag[code] += 1
        elif x.get('type') == 'result':
            cost = x.get('total_cost_usd', cost)
    st = int(open(os.path.join(d, 'start_ts')).read()); en = int(open(os.path.join(d, 'end_ts')).read())
    return dict(build=d.split('runs/')[-1], cost=round(cost, 2), min=(en - st) // 60, calls=calls, skills_kb=read['skills'] // 1000, docs_kb=read['docs'] // 1000,
                errors=sum(diag.values()), wiring=sum(v for k, v in diag.items() if k in WIRE), e0013=diag['E0013'], w3055=diag['W3055'], out_tok=usage['out'], top=dict(diag.most_common(4)))
if __name__ == '__main__':
    for d in sys.argv[1:]:
        r = one(d.rstrip('/')); print(json.dumps(r))

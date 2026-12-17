#!/usr/bin/env python3
"""Cycle 10 measures per build, from its stream and app. Usage: tools/c10_measures.py <round> ..."""
import json, os, re, sys, glob

R = os.path.expanduser('~/Work/testing-apps/idiom-experiment/runs')


def results(stream):
    """Yield (call_index, tool_result_text, in_scratch) for each tool result, in order.

    in_scratch: the call names a scratchpad path (a copy, or only a log file there); reported, not excluded.
    """
    calls, inputs = 0, {}
    for line in open(stream):
        try:
            d = json.loads(line)
        except ValueError:
            continue
        if d.get('type') == 'assistant':
            for c in d['message']['content']:
                if c.get('type') == 'tool_use':
                    calls += 1
                    inputs[c.get('id')] = json.dumps(c.get('input'))
        if d.get('type') == 'user':
            for c in d['message']['content']:
                if isinstance(c, dict) and c.get('type') == 'tool_result':
                    t = c.get('content')
                    yield calls, (t if isinstance(t, str) else json.dumps(t)), 'scratchpad' in inputs.get(c.get('tool_use_id'), '')


def measure(d):
    s = f'{d}/stream.jsonl'
    out = {'build': '/'.join(d.split('/')[-2:]), 'model': open(f'{d}/model').read().strip()}
    out['minutes'] = (int(open(f'{d}/end_ts').read()) - int(open(f'{d}/start_ts').read())) // 60
    runs = {k: 0 for k in ('E1146', 'E2016', 'E2017', 'E2373', 'E1222', 'E2346', 'E2018')}
    codes, signin_undefined, calls, scratch = set(), 0, 0, 0
    for calls, t, in_scratch in results(s):
        found = set(re.findall(r'error\[(E\d{4})\]', t))
        scratch += bool(found) and in_scratch
        codes |= found
        for k in runs:
            if k in found:
                runs[k] += 1
        if "no way of signing in is 'undefined'" in t or '/__jac/auth/undefined' in t:
            signin_undefined += 1
    out['tool_calls'] = calls
    out['distinct_errors'] = len(codes)
    out['results_with'] = runs
    out['results_naming_scratchpad'] = scratch
    out['signin_undefined'] = signin_undefined
    fronts = [f for f in glob.glob(f'{d}/app/**/front*.jac', recursive=True) if '/.jac/' not in f]
    text = ''.join(open(f).read() for f in fronts)
    if fronts:
        out['page_keeps_file'] = {'setInterval': 'setInterval' in text, 'pagehide': 'pagehide' in text}
    return out


if __name__ == '__main__':
    for rnd in sys.argv[1:]:
        for d in sorted(glob.glob(f'{R}/{rnd}/*/')):
            d = d.rstrip('/')
            if os.path.exists(f'{d}/end_ts'):
                print(json.dumps(measure(d)))

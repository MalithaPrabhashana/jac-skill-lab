#!/usr/bin/env python3
"""Export the working folder into the jac-skill-lab repo, grouped by cycle.

    python3 tools/export_to_repo.py <repo checkout>

A cycle is one docs change, from finding the problem to the PR (or the decision not to ship).
To add a cycle: add a row to CYCLES (rounds by prefix under runs/, files under scores/),
write cycles/<id>/README.md in the repo, and run this again. Raw logs (*.jsonl) are never
copied: they may hold API keys. They stay in the working folder, so builders can still be
interviewed.
"""
import os, re, shutil, subprocess, sys

SRC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DST = os.path.abspath(sys.argv[1])
HOME = os.path.expanduser('~')

# id, round-folder prefixes under runs/ (launch scripts and logs match the same prefixes), files under scores/
CYCLES = [
    ('00-neojac-first-look', [], []),
    ('01-baseline-on-release', ['2026-12-12-planboard', '2026-12-13-studygraph'],
     ['2026-12-12-planboard-shipped.md', '2026-12-13-studygraph-shipped.md', 'log-review-2026-12-13.md',
      'struggle-2026-12-13.json', 'struggle-2026-12-13.md', 'read-usage.tsv', 'read-usage-summary.txt']),
    ('02-typed-edges-pr281', ['2026-12-14-studygraph', '2026-12-14-cli', 'launch-2026-12-14.', 'launch-2026-12-14-c', 'launch-2026-12-14-d', 'launch-2026-12-14-e',
      '2026-12-14-a-', '2026-12-14-a2-', '2026-12-14-b-', '2026-12-14-c-', '2026-12-14-d-', '2026-12-14-e-'],
     ['fix-v1-on-0.6.11.diff', 'fix-all-five-files-2026-12-14.diff', 'full-rules-2026-12-14', 'pr-281-body.md',
      'pr-281-edit-in-place-2026-12-14.diff', 'held-back-llm-provider-and-sem.diff', 'pr-291-body.md']),
    ('03-new-app-types', ['2026-12-14-scout', 'launch-2026-12-14-scout'], []),
    ('04-unified-skills-pr302', ['2026-12-15-', 'launch-2026-12-15-'],
     ['blind-key-2026-12-15.json', 'blind2-key.json', 'unified-results-2026-12-15.json', 'pr-302-body.md', 'pr-302-cuts-comment.md']),
    ('05-docs-pages-pr307', ['2026-12-16-pages', '2026-12-16-p3', '2026-12-16-p4', 'launch-2026-12-16-pages', 'interview-2026-12-16', 'interview-p3', 'interview-p4'],
     ['docs-audit-by-and-sem-2026-12-15.md', 'docs-audit-layers-wiring-edges-2026-12-15.md', 'docs-pages-round-findings-2026-12-15.md',
      'pages-round2-fixlist-2026-12-16.md', 'pages-results-2026-12-16.json', 'p3-results-2026-12-16.json',
      'blind3-key.json', 'blind4-key.json', 'blind5-key.json', 'pr-pages-body.md']),
    ('06-reserved-words-not-shipped', ['2026-12-16-kw', 'launch-2026-12-16-kw'], []),
    ('07-game-desktop-plugins', ['2026-12-16-c08a', '2026-12-17-c08b', 'launch-2026-12-16-c08a', 'launch-2026-12-17-c08b', 'interview-2026-12-17-c08b'],
     ['2026-12-16-c08a-findings.md', 'issue-gpt5mini-draft.md', 'pr-cycle-08-body.md', 'cycle-08-before-after.svg',
      'blind6-key.json', 'score-tidepool.json', 'score-shelfnote.json', 'score-onefile.json']),
    ('08-signin-wires-saves-pr331', ['2026-12-18-c10a', '2026-12-18-c10b', '2026-12-18-c11c', 'launch-2026-12-18-c1', 'interview-2026-12-18-c1'],
     ['2026-12-18-c10a-findings.md', '2026-12-18-measures.jsonl', 'blind10-key.json', 'blind10-scores.json', 'blind10-verdicts',
      'pr-cycle10-body.md', 'issue-store-glob-sum-draft.md', 'issue-check-file-ui-plugin-draft.md', 'issue-dom-set-name-draft.md']),
]
EXTRA = {'00-neojac-first-look': [(os.path.expanduser('~/Work/Jaseci/agent-skills/jac-skill-lab/experiments/2026-12-08-neojac-first-look'), 'builds')],
         '05-docs-pages-pr307': [('archive/scratch-2026-12-16', 'notes/scoring-and-checks')]}

SKIP_DIRS = {'node_modules', '.jac', '.neojac', 'dist', '.bin', 'bin', '.git', '__pycache__'}
SKIP_NAMES = {'stderr.txt', '.DS_Store', 'allmain.txt'}
MAX = 5 * 1024 * 1024

def wanted(path):
    n = os.path.basename(path)
    if n.endswith('.jsonl') or n.endswith('.stderr.txt') or n in SKIP_NAMES or n.startswith('.env'):
        return False
    if n.endswith(('.so', '.dylib', '.wasm')) or os.path.getsize(path) > MAX:
        return False
    return True

def copy(src, dst):
    if os.path.isfile(src):
        if wanted(src):
            os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copy2(src, dst)
        return
    for root, dirs, files in os.walk(src):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for f in files:
            p = os.path.join(root, f)
            if os.path.islink(p) or not wanted(p):
                continue
            q = os.path.join(dst, os.path.relpath(p, src))
            os.makedirs(os.path.dirname(q), exist_ok=True); shutil.copy2(p, q)

def main():
    # generated parts are rebuilt; README.md files written by hand are kept
    for d in ('apps', 'tools'):
        shutil.rmtree(os.path.join(DST, d), ignore_errors=True)
    for f in ('rules.md', 'interview-six-questions.txt'):  # method/README.md is written by hand
        p = os.path.join(DST, 'method', f)
        if os.path.exists(p):
            os.remove(p)
    for cid, _, _ in CYCLES:
        for sub in ('builds', 'launch', 'notes', 'interview-questions'):
            shutil.rmtree(os.path.join(DST, 'cycles', cid, sub), ignore_errors=True)
    copy(f'{SRC}/rules/RULES.md', f'{DST}/method/rules.md')
    copy(f'{SRC}/tools/interview-six-questions.txt', f'{DST}/method/interview-six-questions.txt')
    copy(f'{SRC}/scores/2026-12-14-interview-method-record.md', f'{DST}/notebook.md')
    copy(f'{SRC}/apps', f'{DST}/apps')
    copy(f'{SRC}/tools', f'{DST}/tools')
    copy(f'{SRC}/report', f'{DST}/report')
    copy(f'{SRC}/scores/journey-data.json', f'{DST}/report/journey-data.json')
    copy(f'{SRC}/scores/build-index.tsv', f'{DST}/builds.tsv')
    runs = sorted(os.listdir(f'{SRC}/runs'))
    used = set()
    for cid, prefixes, notes in CYCLES:
        base = f'{DST}/cycles/{cid}'
        for name in runs:
            if not any(name.startswith(p) for p in prefixes) or name in used:
                continue
            used.add(name)
            src = f'{SRC}/runs/{name}'
            if name.startswith('launch-'):
                copy(src, f'{base}/launch/{name}')
            elif name.startswith('interview-'):
                copy(src, f'{base}/interview-questions/{name}')
            elif os.path.isdir(src):
                copy(src, f'{base}/builds/{name}')
            else:
                copy(src, f'{base}/launch/{name}')  # a build's own launcher log
        for n in notes:
            copy(f'{SRC}/scores/{n}', f'{base}/notes/{n}')
        for s, d in EXTRA.get(cid, []):
            copy(s if s.startswith('/') else f'{SRC}/{s}', f'{base}/{d}')
    left = [n for n in runs if n not in used and not n.startswith('netfail') and n.startswith(('2026', 'launch', 'interview'))]
    if left:
        print('not in any cycle:', *left, sep='\n  ')
    # local paths and the user's home become ~
    for root, dirs, files in os.walk(DST):
        dirs[:] = [d for d in dirs if d != '.git']
        for f in files:
            p = os.path.join(root, f)
            try:
                t = open(p, encoding='utf-8').read()
            except (UnicodeDecodeError, OSError):
                continue
            u = t.replace(HOME, '~')
            if u != t:
                open(p, 'w', encoding='utf-8').write(u)

main()

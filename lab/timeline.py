#!/usr/bin/env python3
"""One student run as a short numbered timeline, for reading where it went wrong.

Usage: lab/timeline.py <run_dir | transcript.jsonl[.gz]> [--full]
  run_dir = experiments/<exp>/results/<batch>/<run>   (reads transcript.jsonl.gz and result.json)

Each line is one tool call: what it did, and for jac commands whether it worked. A failing jac call
shows its first error lines. The student's own words between calls are shown cut to one line, so
the reason for a change is visible. --full prints whole error blocks and whole texts.
"""
import gzip, json, os, re, sys

ERR_LINE = re.compile(r"(error\[E\d{4}\][^\n]*|Error:[^\n]*|Traceback[^\n]*|signal \d+[^\n]*|FAILED[^\n]*|\w+Error:[^\n]*)")


def text_of(content):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return "\n".join(c.get("text", "") for c in content if isinstance(c, dict))
    return ""


def one_line(s, n=150):
    s = " ".join(s.split())
    return s if len(s) <= n else s[: n - 3] + "..."


def jac_outcome(cmd, res, full):
    if not re.search(r"(^|\s|;|&)jac\s", cmd):
        return ""
    errs = ERR_LINE.findall(res)
    if not errs:
        if re.search(r"\d+ failed|FAILED", res):
            return "  -> tests failed"
        return "  -> ok"
    errs = list(dict.fromkeys(e.strip() for e in errs))
    shown = errs if full else errs[:3]
    more = "" if full or len(errs) <= 3 else f" (+{len(errs) - 3} more)"
    return "  -> " + " | ".join(one_line(e, 140) for e in shown) + more


def main(arg, full):
    path, result = arg, None
    if os.path.isdir(arg):
        path = os.path.join(arg, "transcript.jsonl.gz")
        if not os.path.exists(path):
            path = os.path.join(arg, "transcript.jsonl")
        rj = os.path.join(arg, "result.json")
        if os.path.exists(rj):
            result = json.load(open(rj))
    opener = gzip.open if path.endswith(".gz") else open
    events = []
    results = {}
    for line in opener(path, "rt", errors="replace"):
        try:
            ev = json.loads(line)
        except ValueError:
            continue
        msg = ev.get("message") or {}
        content = msg.get("content") if isinstance(msg, dict) else None
        for c in content if isinstance(content, list) else []:
            if not isinstance(c, dict):
                continue
            if ev.get("type") == "assistant" and c.get("type") == "tool_use":
                events.append(("use", c))
            elif ev.get("type") == "assistant" and c.get("type") == "text" and c.get("text", "").strip():
                events.append(("say", c.get("text")))
            elif ev.get("type") == "user" and c.get("type") == "tool_result":
                results[c.get("tool_use_id")] = text_of(c.get("content"))

    if result:
        print(f"# {result.get('task')} / {result.get('arm')} / r{result.get('run')}: pass={result.get('pass')} "
              f"tests={result.get('tests_passed')}/{result.get('tests_total')} turns={result.get('turns')} "
              f"cost=${result.get('cost_usd') or 0:.2f} skills_loaded={result.get('skills_loaded')} "
              f"timed_out={result.get('agent_timed_out')}")
        if result.get("failed_tests"):
            print(f"# failed tests: {result['failed_tests']}")
    n = 0
    for kind, c in events:
        if kind == "say":
            print(f"     say: {c.strip() if full else one_line(c, 160)}")
            continue
        n += 1
        name, inp = c.get("name"), c.get("input") or {}
        res = results.get(c.get("id"), "")
        if name == "Bash":
            cmd = inp.get("command", "")
            line = f"{n:3}. $ {one_line(cmd, 110)}{jac_outcome(cmd, res, full)}"
        elif name in ("Write",):
            body = inp.get("content", "")
            line = f"{n:3}. write {inp.get('file_path', '').split('/work/')[-1]} ({body.count(chr(10)) + 1} lines)"
        elif name in ("Edit", "MultiEdit"):
            line = f"{n:3}. edit  {inp.get('file_path', '').split('/work/')[-1]}: {one_line(inp.get('old_string', ''), 50)} => {one_line(inp.get('new_string', ''), 50)}"
        elif name == "Read":
            line = f"{n:3}. read  {inp.get('file_path', '')}"
        elif name == "Skill":
            line = f"{n:3}. SKILL {inp.get('skill')}"
        else:
            line = f"{n:3}. {name} {one_line(json.dumps(inp), 100)}"
        if re.search(r"requested permissions|was blocked|Permission to use|haven't granted|requires approval", res):
            line += "  -> DENIED"
        print(line)


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--full"]
    if not args:
        sys.exit(__doc__)
    main(args[0], "--full" in sys.argv)

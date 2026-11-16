#!/usr/bin/env python3
"""Count where a student stumbled, from its stream-json transcript. Prints one JSON object.

Usage: lab/stumbles.py <transcript.jsonl | transcript.jsonl.gz>

Fields:
  jac_calls         {check, run, test, guide, other} number of jac commands by kind
  failed            {check, run, test} how many of those came back failing
  crashes           jac run results that died in the compiler or runtime (signal, Traceback)
  checks_to_clean   jac check calls up to and including the first clean one (null = never clean)
  error_codes       {E1234: calls that reported it}
  warning_codes     {W1234: calls that reported it}
  messages          [{code, msg}] first message seen for each code, for reading
  guide_attempts    tries to run `jac guide` (blocked for students; shows what they wanted)
  edits             Write + Edit calls
  reads             Read / Glob / Grep / cat / ls calls
  skills_loaded     Skill tool calls, in order
  outside_tries     tool calls that name a path outside the run folder (/Users/..., ~/...)
  denied            tool calls the permission system refused
"""
import gzip, json, re, sys

ERR = re.compile(r"error\[(E\d{4})\]:?\s*([^\n]*)")
WARN = re.compile(r"warning\[(W\d{4})\]:?\s*([^\n]*)")


def text_of(content):
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return "\n".join(c.get("text", "") for c in content if isinstance(c, dict))
    return ""


def kind_of(cmd):
    m = re.search(r"(?:^|[;&|]\s*|\s)jac\s+(\w+)", cmd)
    if not m:
        return None
    k = m.group(1)
    return k if k in ("check", "run", "test", "guide") else "other"


def main(path):
    uses, results = [], {}
    opener = gzip.open if path.endswith(".gz") else open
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
                uses.append(c)
            elif ev.get("type") == "user" and c.get("type") == "tool_result":
                results[c.get("tool_use_id")] = text_of(c.get("content"))

    out = {"jac_calls": {"check": 0, "run": 0, "test": 0, "guide": 0, "other": 0},
           "failed": {"check": 0, "run": 0, "test": 0}, "crashes": 0,
           "checks_to_clean": None, "error_codes": {}, "warning_codes": {},
           "messages": [], "guide_attempts": 0, "edits": 0, "reads": 0, "skills_loaded": [],
           "outside_tries": 0, "denied": 0}
    seen_codes, n_checks = set(), 0
    for u in uses:
        name, inp = u.get("name"), u.get("input") or {}
        res = results.get(u.get("id"), "")
        flat = json.dumps(inp)
        if re.search(r"/Users/|~/|Library/Caches", flat):
            out["outside_tries"] += 1
        if re.search(r"requested permissions|was blocked|Permission to use|not available in this environment|haven't granted", res):
            out["denied"] += 1
        if name in ("Write", "Edit", "MultiEdit"):
            out["edits"] += 1
        elif name in ("Read", "Glob", "Grep"):
            out["reads"] += 1
        elif name == "Skill":
            out["skills_loaded"].append(inp.get("skill"))
        elif name == "Bash":
            cmd = inp.get("command", "")
            k = kind_of(cmd)
            if k is None:
                if re.match(r"\s*(cat|ls)\b", cmd):
                    out["reads"] += 1
                continue
            out["jac_calls"][k] += 1
            if k == "guide":
                out["guide_attempts"] += 1
                continue
            for rx, key in ((ERR, "error_codes"), (WARN, "warning_codes")):
                for code in {m.group(1) for m in rx.finditer(res)}:
                    out[key][code] = out[key].get(code, 0) + 1
                for m in rx.finditer(res):
                    if m.group(1) not in seen_codes:
                        seen_codes.add(m.group(1))
                        out["messages"].append({"code": m.group(1), "msg": m.group(2)[:160]})
            bad = bool(re.search(r"FAILED|\d+ errors?,|✖ Error|Traceback|signal \d+|\d+ failed", res))
            if k in out["failed"] and bad:
                out["failed"][k] += 1
            if k == "run" and re.search(r"signal \d+|Traceback|kernel .* died", res):
                out["crashes"] += 1
                m = re.search(r"(✖ Error:[^\n]*|\w*Error:[^\n]*)", res)
                if m:
                    out["messages"].append({"code": "RUNTIME", "msg": m.group(1)[:160]})
            if k == "check":
                n_checks += 1
                if not bad and out["checks_to_clean"] is None:
                    out["checks_to_clean"] = n_checks
    print(json.dumps(out))


if __name__ == "__main__":
    main(sys.argv[1])

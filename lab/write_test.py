#!/usr/bin/env python3
"""Write one test through the forge's whole gate (writer, adversary fake with the checklist hidden,
judge, reviewer), outside a forge run. For a test a person asks for: a bigger app, an area the forge
did not pick, a test for a skill someone wrote by hand.

    python3 lab/write_test.py <experiment> --area '{"id": "mixed", "name": "...", "example_request": "..."}' \
        --folder areas/mixed/heldout/mixed-exam [--kind exam] [--caps-from <test folder>] [--budget 30]

--caps-from: the new test's area items must test the same capabilities as that test's area items
(the forge's D15 rule), so a skill tuned on one is judged fairly on the other.
Any extra instructions for the writer go in the area JSON as "note".
Exit 0 when the test passed its gate, 1 when it failed twice. Events and gate records go to
experiments/<experiment>/forge/, so the dashboard shows the work as it happens.
"""
import argparse, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import LAB, Forge, Stop  # noqa: E402


def main():
    p = argparse.ArgumentParser()
    p.add_argument("experiment")
    p.add_argument("--area", required=True, help="area JSON: id, name, example_request, optional note")
    p.add_argument("--folder", required=True, help="where to write the test, relative to the lab")
    p.add_argument("--kind", default="exam", choices=["practice", "exam"])
    p.add_argument("--caps-from", default=None)
    p.add_argument("--budget", type=float, default=30)
    p.add_argument("--agent-model", default="sonnet")
    a = p.parse_args()
    a.student, a.par, a.runs = "haiku", 2, 3
    info = json.loads(a.area)
    area = info["id"]
    os.chdir(LAB)
    fg = Forge(a)
    d = fg.state["data"]
    d.setdefault("areas", {})[area] = info
    if a.caps_from:
        d.setdefault("practice", {})[area] = a.caps_from
    fg.save()
    folder = os.path.join(LAB, a.folder)
    fg.emit("forge", status="start", budget=a.budget, test_kind=a.kind, area=area, folder=a.folder)
    try:
        # capabilities reach the writer for an exam, or for a practice test given something to avoid
        ok = fg.write_test(area, a.kind, folder, avoid=[os.path.join(LAB, a.caps_from)] if a.caps_from and a.kind == "practice" else ())
    except Stop as e:
        fg.emit("forge", status="stopped", reason=str(e), spent=fg.spent())
        sys.exit(3)
    fg.emit("forge", status="done", ok=ok, spent=fg.spent())
    print(json.dumps({"ok": ok, "folder": a.folder, "spent": fg.spent()}))
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()

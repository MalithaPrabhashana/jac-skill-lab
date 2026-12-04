#!/usr/bin/env python3
"""Check one existing test the way the forge gate does: an adversary fakes the area's feature
(without seeing the checklist), then the judge runs the reference, each known-bad app and the fake.

Usage: python3 lab/check_test.py <experiment> <test_folder> --area-json '<{"id":..,"name":..}>'
           [--agent-model sonnet] [--budget 30] [--no-adversary] [--write practice|exam]
--write: have the test writer write the test into <test_folder> first (the forge's write_test: writer,
adversary, gate, one retry), so one test can be made without a whole forge run.
Prints the gate lines; costs go to experiments/<experiment>/forge/ like a forge run.
"""
import argparse, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import Forge, FAKE, LAB  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("experiment")
ap.add_argument("folder")
ap.add_argument("--area-json", required=True)
ap.add_argument("--agent-model", default="sonnet")
ap.add_argument("--budget", type=float, default=30)
ap.add_argument("--no-adversary", action="store_true")
ap.add_argument("--write", choices=["practice", "exam"])
a = ap.parse_args()
os.chdir(LAB)
info = json.loads(a.area_json)
fg = Forge(argparse.Namespace(experiment=a.experiment, agent_model=a.agent_model, budget=a.budget))
fg.state["data"].setdefault("areas", {})[info["id"]] = info
folder = os.path.abspath(a.folder)
if a.write:
    ok = fg.write_test(info["id"], a.write, folder)
    print(("ACCEPTED" if ok else "REJECTED twice") + f"\nspent so far in {a.experiment}: ${fg.spent():.2f}")
    sys.exit(0 if ok else 1)
if not a.no_adversary and not os.path.isdir(os.path.join(folder, "judge", "known-bad", FAKE)):
    print(fg.adversary(info["id"], folder))
ok, summary = fg.gate(folder, f"check-{os.path.basename(folder)}")
print(("PASS" if ok else "REJECT") + "\n" + summary)
print(f"spent so far in {a.experiment}: ${fg.spent():.2f}")

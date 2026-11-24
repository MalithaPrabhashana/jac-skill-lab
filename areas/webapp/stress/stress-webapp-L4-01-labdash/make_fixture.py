"""Write the fake lab the task reads: python3 make_fixture.py <dir>. Kept so the fixture can be rebuilt."""
import json, os, sys
root = sys.argv[1]
def w(path, text):
    p = os.path.join(root, path); os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w").write(text)
def res(exp, batch, task, arm, run, ok, turns, cost, tp=0, tt=0):
    name = f"{task}__{arm}__r{run}"
    w(f"experiments/{exp}/results/{batch}/{name}/result.json", json.dumps(
        {"task": task, "arm": arm, "run": run, "pass": ok, "tests_passed": tp, "tests_total": tt,
         "turns": turns, "cost_usd": cost}))

A = "2026-01-02-alpha"
w(f"experiments/{A}/REPORT.md", "# alpha: short skills\n\nTwo short skills cut the turns students need from 60.0 to 25.0.\nEvery run passed.\n\nThe overseer ran it alone.\n\n## Setup\n\n| Item | Value |\n|---|---|\n| jac | 0.39.2 |\n\n## Notes\n\nNothing else.\n")
w(f"experiments/{A}/plans/explore.plan", "# Students without a skill,\n# to see what they get wrong.\ntask-L1-a none 2\n\ntask-L2-b none 1\n")
w(f"experiments/{A}/plans/final.plan", "task-L1-x none 1\ntask-L1-x today-alpha 2\ntask-L1-x new-alpha 2\n")
w(f"experiments/{A}/plans/final-extra.plan", "# Two more runs for the compared arms.\ntask-L2-y today-alpha 1\ntask-L2-y new-alpha 1\n")
w(f"experiments/{A}/logs/explore.stop", "Cut for budget at 02:36.\n")
res(A, "explore", "task-L1-a", "none", 1, True, 40, 1.0)
res(A, "explore", "task-L1-a", "none", 2, True, 50, 1.5)
res(A, "final", "task-L1-x", "none", 1, False, 90, 3.0, 3, 10)
res(A, "final", "task-L1-x", "today-alpha", 1, True, 60, 2.0, 10, 10)
res(A, "final", "task-L1-x", "today-alpha", 2, True, 70, 2.5, 10, 10)
res(A, "final", "task-L1-x", "new-alpha", 1, True, 20, 0.5, 10, 10)
res(A, "final", "task-L1-x", "new-alpha", 2, True, 30, 0.75, 10, 10)
res(A, "final-extra", "task-L2-y", "today-alpha", 1, True, 50, 1.25, 8, 8)
res(A, "final-extra", "task-L2-y", "new-alpha", 1, True, 25, 0.5, 8, 8)

B = "2026-01-01-beta"
w(f"experiments/{B}/README.md", "# beta\n\nQuestion: does the sandbox matter?\nSame tasks.\n\n## Files\n\nplans and results.\n\n## Result\n\nYes, a little.\n\n## Later\n\nMore runs.\n")
w(f"experiments/{B}/plans/final.plan", "task-L3-z today-beta 1\ntask-L3-z new-beta 1\n")
w(f"experiments/{B}/plans/v1.plan", "task-L1-q v1-beta 3\n")
w(f"experiments/{B}/logs/v1.stop", "stop requested from the dashboard\n")
res(B, "final", "task-L3-z", "today-beta", 1, True, 100, 3.0, 5, 5)
res(B, "final", "task-L3-z", "new-beta", 1, False, 80, 2.0, 4, 5)
res(B, "v1", "task-L1-q", "v1-beta", 1, True, 33, 0.66)
res(B, "v1", "task-L1-q", "v1-beta", 9, True, 31, 0.5)

G = "2026-01-03-gamma"
w(f"experiments/{G}/plans/final.plan", "# Not run yet.\ntask-L1-g new-gamma 2\n")
os.makedirs(os.path.join(root, "experiments/_scratch"), exist_ok=True)

w("areas/alpha/skills/v1/skill-a/SKILL.md", "---\nname: skill-a\n---\n\n# Skill A\n\nUse the graph.\n")
w("areas/alpha/skills/new/skill-a/SKILL.md", "---\nname: skill-a\n---\n\n# Skill A\n\nUse the graph.\n")
w("areas/alpha/skills/new/skill-b/SKILL.md", "# Skill B\n\nOne two three four five.\n")
w("areas/beta/skills/v1/only/SKILL.md", "# Only\n\nShort.\n")
os.makedirs(os.path.join(root, "areas/empty"), exist_ok=True)

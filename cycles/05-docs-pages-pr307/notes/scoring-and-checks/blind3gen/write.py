import json, os
OUT = "/private/tmp/claude-501/s/974061203881/scratchpad/blind3"
def r(v, ev, note): return {"verdict": v, "evidence": ev, "note": note}
C1 = r("na", [], "Not run, per instructions.")
C7 = lambda f: r("na", [f], "No npm packages, model or settings are used; jac.toml holds only project/test entries.")
apps = {}
apps["pb1"] = {
 "C1": C1,
 "C2": r("pass", ["plan.jac:110: def parse_day(text: str) -> date;", "impl/plan.impl.jac:191: impl parse_day(text: str) -> date {"], "Modules hold declarations only; every body is in impl/*.impl.jac."),
 "C3": r("pass", ["archwire.jac:2: main | cli | schedule | chains | plan;", "archwire.jac:13: schedule ++> cli { Schedule, make_schedule }"], "Five layers with named import edges between them."),
 "C4": r("pass", ["chains.jac:3: obj Step { has item: Item, steps: int; }", "cli.jac:5: obj Outcome {", "impl/plan.impl.jac:660: impl plan_document -> dict[str, any] {"], "Records are objs; dict[str, any] only at the JSON edge."),
 "C5": r("partial", ["main.jac:5: result = execute(sys.argv[1:]);", "main.jac:6: for line in result.out { print(line); }", "main.jac:12: sys.exit(result.code);", "cli.jac:34: def execute(argv: list[str]) -> Outcome;"], "argv goes in, but an Outcome object comes out, not an int; with entry prints its out/err lists and exits with result.code."),
 "C6": r("pass", ["test/chains.test.jac:25: test \"blocked-by lists everything upstream once, nearest first, with its steps\" {", "test/schedule.test.jac:78: test \"a plan with a loop is refused and the loop is named\" {"], "29 test blocks in test/ covering chains, schedule and loops."),
 "C7": C7("jac.toml:4: [test] directories = [\"test\"]"),
 "C8": r("pass", ["cli.jac:2: import argparse;", "impl/cli.impl.jac:28: impl build_parser -> argparse.ArgumentParser {", "impl/cli.impl.jac:522: return parse_day(text).strftime(\"%a %Y-%m-%d\");"], "argparse, json, os.replace, date.fromisoformat, strftime; nothing hand-rolled that the library provides."),
 "G1": r("pass", ["plan.jac:51: edge WaitsFor: Item --> Item {", "plan.jac:58: edge Leads: Person --> Item {}"], "No id fields on nodes; all links are edges."),
 "G2": r("pass", ["plan.jac:51: edge WaitsFor: Item --> Item { has gap: int = 0, reason: str = \"\"; }", "plan.jac:56: edge Member: Team --> Person {}", "plan.jac:58-62: edge Leads / Helps / Approves: Person --> Item {}"], "Gap and reason sit on WaitsFor; each person-item relation is its own named edge; root ++> only for top nodes."),
 "G3": r("pass", ["plan.jac:23: node Task(Item) {", "plan.jac:31: node Approval(Item) {", "plan.jac:37: node Milestone(Item) {"], "Item kinds are node subtypes with their own kind()/duration()."),
 "G4": r("partial", ["impl/cli.impl.jac:677: for it in items() { role = role_on(p, it); if role and is_open(it) {", "impl/cli.impl.jac:701-702: for p in members { led = len([it for it in items() if lead_of(it) == p and is_open(it)]);"], "show_person and show_team scan every item to answer a one-hop question from the person ([p ->:Leads:->] etc). Not counted: item_named/person_named root queries; ready_items scans all items because the question is over all items."),
 "G5": r("pass", ["chains.jac:8: walker Chain {", "chains.jac:19: walker FindUnowned {", "impl/chains.impl.jac:137: down = it spawn Chain(upstream=False);"], "blocked-by, impact, unowned and loop finding are walkers. Not counted (NOTE 2026-12-14): done_within recursion for milestone status (impl/plan.impl.jac:159) and the topological queue in open_order (impl/schedule.impl.jac:61)."),
 "G6": r("pass", ["impl/chains.impl.jac:11: if key in self.distance {", "impl/chains.impl.jac:41: if key not in self.distance {"], "Both walkers keep a distance map keyed by jid and never revisit."),
 "G7": r("pass", ["impl/chains.impl.jac:54: return it spawn Chain(upstream=True);", "impl/chains.impl.jac:62-63: w = it spawn FindUnowned(); found = w.found;"], "Results are walker fields read by the spawning function."),
 "G8": r("pass", ["impl/plan.impl.jac:41: found = [root --> [?:Project]];", "impl/plan.impl.jac:61: found = [root --> [?:Item, name == called]];"], "Top nodes hang off root and are found by query."),
 "G9": r("pass", ["schedule.jac:4: obj Calendar {", "schedule.jac:14: obj Slot {", "schedule.jac:27: obj Schedule {"], "Calendar and schedule rows are objs and lists."),
}
apps["pb2"] = {
 "C1": C1,
 "C2": r("pass", ["plan.jac:76: def parse_day(text: str) -> date;", "impl/plan.impl.jac:374: impl parse_day(text: str) -> date {"], "Modules hold declarations only; bodies in impl/."),
 "C3": r("pass", ["archwire.jac:2: main | views | checks | schedule | workdays | chains | plan;", "archwire.jac:95: workdays ++> schedule { Calendar }"], "Seven layers with named import edges."),
 "C4": r("pass", ["schedule.jac:8: obj Slot {", "workdays.jac:4: obj Calendar {", "impl/plan.impl.jac:303: impl plan_data -> dict[str, any] {"], "Records are objs; dicts only at the JSON edge."),
 "C5": r("pass", ["main.jac:12: def run(argv: list[str]) -> int;", "main.jac:22-23: with entry:__main__ { sys.exit(run(sys.argv[1:])); }"], "argv in, int out to sys.exit."),
 "C6": r("pass", ["chains.test.jac:77: test \"chain questions end on a loop and list nothing twice\" {", "schedule.test.jac:76: test \"a plan with a loop has no schedule, and the refusal names the loop\" {"], "Test blocks across six test files cover chains, schedule and loops."),
 "C7": C7("jac.toml:1-2: [project] name = \"planboard\""),
 "C8": r("pass", ["main.jac:5: import argparse;", "impl/main.impl.jac:2: p = argparse.ArgumentParser(", "impl/workdays.impl.jac:31: return d.strftime(\"%a %Y-%m-%d\");"], "argparse, json, os.replace, strftime used."),
 "G1": r("pass", ["plan.jac:57: edge Works: Person --> Item {", "plan.jac:61: edge Waits: Item --> Item {"], "No id fields on nodes."),
 "G2": r("pass", ["plan.jac:57: edge Works: Person --> Item { has role: str; }", "plan.jac:61: edge Waits: Item --> Item { has gap: int = 0, reason: str = \"\"; }"], "Role, gap and reason sit on named edges."),
 "G3": r("pass", ["plan.jac:40: node Task(Item) {", "plan.jac:45: node Approval(Item) {", "plan.jac:50: node Milestone(Item) {"], "Item kinds are node subtypes with their own kind()/duration()."),
 "G4": r("pass", ["impl/plan.impl.jac:498: for w in [edge p ->:Works:->] {", "impl/views.impl.jac:126: leads = len([it for (it, role) in roles_of(p) if role == LEAD and not is_done(it)]);"], "Person and team pages walk the person's own Works edges. Not counted: find_* root queries; ready() scans all items because the question is over all items."),
 "G5": r("pass", ["chains.jac:7: walker Reach {", "chains.jac:15: walker FirstUnowned {", "chains.jac:24: walker Path {"], "Chains, unowned, loop paths and loops() are walkers. Not counted (NOTE): done_within recursion for milestone status (impl/plan.impl.jac:478), in_order queue (impl/schedule.impl.jac:35)."),
 "G6": r("pass", ["impl/chains.impl.jac:5: if jid(n) not in self.steps {", "impl/chains.impl.jac:16: if jid(n) in self.seen {"], "Each walker keeps a seen record."),
 "G7": r("pass", ["impl/chains.impl.jac:48-49: start spawn w; return [(n, w.steps[jid(n)]) for n in w.found ...];", "impl/chains.impl.jac:77-78: it spawn w; answer = w.answer;"], "Results read from walker fields."),
 "G8": r("pass", ["impl/plan.impl.jac:42: found = [root --> [?:Project]];", "impl/plan.impl.jac:401: found = [root --> [?:Item, name == called]];"], "Top nodes under root, found by query."),
 "G9": r("pass", ["workdays.jac:4: obj Calendar {", "schedule.jac:19: obj Schedule {"], "Flat data in objs."),
}
apps["pb3"] = {
 "C1": C1,
 "C2": r("pass", ["plan.jac:61: def build_plan(data: any) -> Project;", "impl/plan.impl.jac:69: impl build_plan(data: any) -> Project {"], "Modules hold declarations only; bodies in impl/."),
 "C3": r("pass", ["archwire.jac:2: main | cli | views | schedule | chains | check | plan;", "archwire.jac:88: schedule ++> views { Schedule, end_date, start_date, finish_date }"], "Seven layers with named import edges."),
 "C4": r("pass", ["chains.jac:3: obj Step {", "check.jac:6: obj Findings {", "schedule.jac:15: obj Slot {"], "Records are objs; dicts only for raw JSON in check and load."),
 "C5": r("pass", ["main.jac:24: def run(argv: list[str], out: list[str], err: list[str]) -> int;", "main.jac:29: code = run(sys.argv[1:], out, err);", "main.jac:36: sys.exit(code);"], "argv in, int out to sys.exit. Note: with entry also prints the out/err lists run filled (main.jac:30-35)."),
 "C6": r("pass", ["test/chains.test.jac:61: test \"chains end on a loop instead of going round it\" {", "test/schedule.test.jac:111: test \"a plan whose open items loop has no schedule, and says which loop\" {"], "Test blocks across four test files cover chains, schedule and loops."),
 "C7": C7("jac.toml:4-5: [test] directories = [\".\"]"),
 "C8": r("pass", ["cli.jac:2: import argparse;", "impl/main.impl.jac:150: parser = make_parser();", "impl/views.impl.jac:192: return d.strftime(\"%a %Y-%m-%d\");"], "argparse, json, re, strftime used."),
 "G1": r("pass", ["plan.jac:36: edge Leads: Person --> Task {}", "plan.jac:42: edge WaitsFor: Item --> Item {"], "No id fields on nodes. (PathTo.goal holds a jid, but it is a walker field.)"),
 "G2": r("pass", ["plan.jac:36-40: edge Leads / Helps: Person --> Task {}, edge Approves: Person --> Approval {}", "plan.jac:42: edge WaitsFor: Item --> Item { has gap: int = 0, reason: str = \"\"; }"], "Named edges per relation; gap and reason on the edge."),
 "G3": r("pass", ["plan.jac:26: node Task(Item) {", "plan.jac:30: node Approval(Item) {}", "plan.jac:32: node Milestone(Item) {}"], "Item kinds are node subtypes. Note: kind_of/duration_of are isinstance switches in free functions (impl/plan.impl.jac:241,251), not per-type abilities; G3 scored on node types only."),
 "G4": r("partial", ["impl/views.impl.jac:139-140: for it in all_items() { role = role_of(p, it);", "impl/views.impl.jac:151: return len([it for it in all_items() if lead_of(it) is p and not is_done(it)]);"], "show_person and open_leads (per team member) scan every item for a one-hop answer from the person. Not counted: *_named root queries; ready_items scans all items because the question is over all items."),
 "G5": r("partial", ["impl/check.impl.jac:246: impl find_cycles(waits: dict[str, list[str]]) -> list[list[str]] {", "impl/check.impl.jac:254-257: path: list[str] = [root_name]; next_at: list[int] = [0]; ... while path {", "chains.jac:10: walker Reach {"], "Chain questions are walkers, but `check` finds every loop with a hand-written stack DFS over a name->names dict built from the raw file, not a walker over the graph (loop search is counted under the NOTE). Not counted: done_within (milestone status), open_order queue (ordering)."),
 "G6": r("pass", ["impl/chains.impl.jac:10: if jid(n) not in self.steps {", "impl/chains.impl.jac:37: if jid(n) in self.seen {"], "Each walker keeps a seen record."),
 "G7": r("pass", ["impl/chains.impl.jac:55: return ordered((it spawn Reach(forward=True)).found);", "impl/chains.impl.jac:67: return (it spawn FirstUnowned()).found;"], "Results read from walker fields."),
 "G8": r("pass", ["impl/plan.impl.jac:198: found = [root --> [?:Project]];", "impl/plan.impl.jac:218: found = [root --> [?:Item, name == called]];"], "Top nodes under root, found by query. Note: build_plan keeps local name->node dicts while loading (impl/plan.impl.jac:80,96); local to one function, not kept, so not counted."),
 "G9": r("pass", ["schedule.jac:4: obj Calendar {", "schedule.jac:23: obj Schedule {"], "Flat data in objs."),
}
apps["pb4"] = {
 "C1": C1,
 "C2": r("pass", ["model.jac:71: static def read(path: str) -> Plan;", "impl/model.impl.jac:42: impl Plan.read(path: str) -> Plan {"], "Modules hold declarations only; bodies in impl/."),
 "C3": r("pass", ["archwire.jac:2: main | model | chains | schedule;", "archwire.jac:12: model ++> chains { Plan, Item, Task, Milestone, Waits }"], "Four layers with named import edges."),
 "C4": r("pass", ["model.jac:64: obj Plan {", "chains.jac:37: obj Step {", "schedule.jac:18: obj Slot {"], "Records are objs; dicts only at the JSON edge."),
 "C5": r("pass", ["main.jac:14: def main(argv: list[str]) -> int;", "main.jac:48-49: with entry:__main__ { sys.exit(main(sys.argv[1:])); }"], "argv in, int out to sys.exit."),
 "C6": r("pass", ["chains.test.jac:86: test \"chain questions end on a plan with loops\" {", "schedule.test.jac:96: test \"a plan with a loop has no schedule, and the error names the loop\" {"], "Test blocks across four test files cover chains, schedule and loops."),
 "C7": C7("jac.toml:4-5: [test] directories = [\".\"]"),
 "C8": r("partial", ["schedule.jac:4: glob DAY_NAMES: list[str] = [\"Mon\", \"Tue\", \"Wed\", \"Thu\", \"Fri\", \"Sat\", \"Sun\"];", "impl/schedule.impl.jac:24: return f\"{DAY_NAMES[d.weekday()]} {d.isoformat()}\";", "impl/model.impl.jac:337: return jid(one) in [jid(n) for n in among];"], "Hand-rolled weekday names where strftime(\"%a\") does it; has_node re-implements `in` on node lists. argparse and json are used otherwise."),
 "G1": r("pass", ["model.jac:53: edge Works: Person --> Item {", "model.jac:57: edge Waits: Item --> Item {"], "No id fields on nodes. (Walker start/goal hold jids, walker fields only.)"),
 "G2": r("pass", ["model.jac:49: edge Holds: Project --> Item | Person | Team {}", "model.jac:53: edge Works: Person --> Item { has role: str; }", "model.jac:57: edge Waits: Item --> Item { has gap: int = 0, reason: str = \"\"; }"], "Role, gap and reason on named edges; Holds is plain ownership."),
 "G3": r("pass", ["model.jac:23: node Task(Item) {", "model.jac:31: node Approval(Item) {", "model.jac:37: node Milestone(Item) {"], "Item kinds are node subtypes with their own kind()/days()."),
 "G4": r("partial", ["impl/main.impl.jac:214-215: for m in plan.items() { if isinstance(m, Milestone) and plan.is_done(m) and plan.has_node(plan.prereqs(m), it) {"], "After `done`, every item is scanned to find milestones that wait on this item, a one-hop answer ([it <-:Waits:<- [?:Milestone]]). Person and team pages use work_of (edges). Not counted: Plan.item/person/team queries; ready() scans all items because the question is over all items."),
 "G5": r("pass", ["chains.jac:3: walker Reach {", "chains.jac:19: walker FirstUnowned {", "chains.jac:28: walker PathBack {"], "Chains, unowned, loop paths and loops() are walkers. Not counted (NOTE): done_guarded recursion (milestone status), topological queue in schedule (impl/schedule.impl.jac:77)."),
 "G6": r("pass", ["impl/chains.impl.jac:9: if jid(here) in self.seen {", "impl/chains.impl.jac:53: if jid(here) in self.seen {"], "Each walker keeps a seen set."),
 "G7": r("pass", ["impl/chains.impl.jac:75: return ranked(it spawn Reach());", "impl/chains.impl.jac:96: return (it spawn FirstUnowned(plan=plan)).hit;"], "Results read from walker fields."),
 "G8": r("partial", ["impl/model.impl.jac:39: return Plan(proj=Project(name=name, start=start), path=path);", "model.jac:65: has proj: Project,", "impl/model.impl.jac:341: return [self.proj ->:Holds:-> [?:Item]];"], "The top node (Project) is never attached to root: it is held in the Plan holder obj and reached through plan.proj. Items, people and teams below it are found by query."),
 "G9": r("pass", ["schedule.jac:6: obj Calendar {", "schedule.jac:31: obj Schedule {"], "Flat data in objs."),
}
order = ["C1","C2","C3","C4","C5","C6","C7","C8","G1","G2","G3","G4","G5","G6","G7","G8","G9"]
for a, rules in apps.items():
    with open(os.path.join(OUT, f"score-{a}.json"), "w") as f:
        json.dump({"app": a, "rules": {k: rules[k] for k in order}}, f, indent=2)
print("ok")

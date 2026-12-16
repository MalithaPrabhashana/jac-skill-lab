import json
D="/private/tmp/claude-501/s/974061203881/scratchpad/blind4/"
def r(v,ev,note=""): return {"verdict":v,"evidence":ev,"note":note}
C1=r("na",[],"Not run, per instructions.")
C7=r("na",[],"No npm packages, model or settings used; jac.toml has only [project] (and [test] where present).")
G9n="Records that are not related things (reach result, slot, calendar, schedule) are objs, lists and dicts."
apps={}
apps["pb1"]={
"C1":C1,
"C2":r("pass",["pb1/plan.jac:60: def parse_date(text: str) -> date;","pb1/impl/plan.impl.jac:33: impl parse_date(text: str) -> date {","pb1/main.jac:45: def main(argv: list[str]) -> int;"],"Only declarations in modules; every body in impl/."),
"C3":r("pass",["pb1/archwire.jac:2: main | plan | chains | sched | check;","pb1/archwire.jac:74: plan ++> sched { Item, Plan, PlanError, ... }","pb1/archwire.jac:90: check ++> main { plan_problems }"],"Five ordered layers with named import rules between them."),
"C4":r("pass",["pb1/chains.jac:3: obj Reach { has item: Item, steps: int; }","pb1/sched.jac:13: obj Slot {","pb1/sched.jac:22: obj Schedule {"],"No class. Dicts only at the JSON edge (plan_data, check on raw file) and as lookup tables."),
"C5":r("pass",["pb1/main.jac:47: with entry:__main__ { sys.exit(main(sys.argv[1:])); }","pb1/impl/main.impl.jac:723: impl main(argv: list[str]) -> int {"]),
"C6":r("pass",["pb1/test/chains.test.jac: test \"blocked-by lists every item back, nearest first, once each\"","pb1/test/sched.test.jac: test \"a plan with a loop is refused, naming the loop, and does not hang\""],"30 test blocks over chains, schedule, loops, check, exit codes."),
"C7":C7,
"C8":r("pass",["pb1/impl/main.impl.jac:2: common = argparse.ArgumentParser(add_help=False);","pb1/impl/main.impl.jac:361: (name, plus, days) = text.rpartition(\"+\");","pb1/impl/plan.impl.jac:35: return date.fromisoformat(text.strip());"],"argparse, datetime, json, os.path used; nothing hand-rolled that the library provides."),
"G1":r("pass",["pb1/plan.jac:47: edge WaitsFor: Item --> Item {","pb1/plan.jac:54: edge Leads: Person --> Item {}"],"No id fields on nodes; all links are edges."),
"G2":r("pass",["pb1/plan.jac:47: edge WaitsFor: Item --> Item { has gap: int = 0, reason: str = \"\"; }","pb1/plan.jac:52: edge Member: Person --> Team {}","pb1/plan.jac:56: edge Helps: Person --> Item {}"],"Named edges per relation; gap and reason on the edge. root ++> for top nodes only."),
"G3":r("pass",["pb1/plan.jac:22: node Task(Item) {","pb1/plan.jac:29: node Approval(Item) {","pb1/plan.jac:34: node Milestone(Item) {","pb1/impl/plan.impl.jac:5: impl Task.duration -> int { return self.estimate; }"],"Three node subtypes with overridden kind/duration."),
"G4":r("pass",["pb1/impl/main.impl.jac:285: for it in [who ->:Leads:->] {","pb1/impl/main.impl.jac:475: owned = [it for it in [p ->:Leads:->] if is_open(it)];","pb1/impl/plan.impl.jac:285: found = [root --> [?:Item, name == called]];"],"Person/team views use edge references. Name lookups are filtered queries (listed, not counted)."),
"G5":r("partial",["pb1/impl/chains.impl.jac:1: impl Chain.step with Item entry {","pb1/impl/chains.impl.jac:15: impl FirstUnowned.step with Item entry {","pb1/impl/chains.impl.jac:60: impl PathTo.step with Item entry {","pb1/impl/chains.impl.jac:105: impl collect_loops(it: Item, color: dict[str, int], stack: list[Item], ...) {","pb1/impl/chains.impl.jac:113: collect_loops(n, color, stack, seen, loops);"],"blocked-by, impact, unowned and loop-on-add are walkers. Counted: find_loops is a recursive function over [it ->:WaitsFor:->] (search for loops). Not counted: done_within (plan.impl:348, milestone status) and wait_order (sched.impl:46, ordering)."),
"G6":r("pass",["pb1/impl/chains.impl.jac:6: if key in self.steps { continue; }","pb1/impl/chains.impl.jac:67: if key in self.came_from { continue; }"],"Every walker keeps a jid record."),
"G7":r("pass",["pb1/impl/chains.impl.jac:32: w = it spawn Chain(forward=False, steps={jid(it): 0}); return w.found;","pb1/impl/chains.impl.jac:46: w = it spawn FirstUnowned(steps={jid(it): 0});"],"Results in walker fields read by the spawning function."),
"G8":r("pass",["pb1/impl/plan.impl.jac:272: return [root --> [?:Item]];","pb1/impl/plan.impl.jac:289: found = [root --> [?:Person, name == called]];","pb1/impl/plan.impl.jac:124: if find_person(pname) is None {"],"Top nodes under root, found by query, also while loading."),
"G9":r("pass",["pb1/sched.jac:4: obj Calendar {","pb1/sched.jac:13: obj Slot {"],G9n),
}
apps["pb2"]={
"C1":C1,
"C2":r("pass",["pb2/model.jac:53: def parse_day(text: str) -> date;","pb2/impl/model.impl.jac:1: impl parse_day(text: str) -> date {"],"Only declarations in modules; every body in impl/."),
"C3":r("pass",["pb2/archwire.jac:2: main | schedule | chains | store | model;","pb2/archwire.jac:146: store ++> main { load_plan, save_plan }"],"Five ordered layers with named import rules."),
"C4":r("pass",["pb2/model.jac:47: obj Wait { has other: Item, gap: int, reason: str; }","pb2/store.jac:25: obj Loaded { has it: Item, doc: dict[str, any]; }","pb2/schedule.jac:13: obj Slot {"],"No class; fixed records are objs. Loaded.doc is the raw JSON record (edge)."),
"C5":r("pass",["pb2/main.jac:73: with entry:__main__ { sys.exit(main(sys.argv[1:])); }","pb2/impl/main.impl.jac:634: impl main(argv: list[str]) -> int {"],"Shape passes. Side note: exit status for check is meant to come from glob found_problems (main.jac:8), set at main.impl.jac:736 without a glob declaration."),
"C6":r("pass",["pb2/chains.test.jac: test \"many paths between two items never list an item twice\"","pb2/schedule.test.jac: test \"a plan with a loop has no schedule, and the loop is named\""],"29 test blocks over chains, schedule, loops, store, exit codes."),
"C7":C7,
"C8":r("pass",["pb2/impl/main.impl.jac:2: p = argparse.ArgumentParser(","pb2/impl/schedule.impl.jac:116: (called, plus, more) = spec.rpartition(\"+\");","pb2/impl/store.impl.jac:386: os.replace(tmp, path);"],"argparse, datetime, json, os used. table() column padding has no library equivalent (not counted, same as pb3/pb4)."),
"G1":r("pass",["pb2/model.jac:42: edge WaitsFor: Item --> Item {","pb2/model.jac:36: edge Leads: Person --> Task {}"],"No id fields on nodes."),
"G2":r("pass",["pb2/model.jac:42: edge WaitsFor: Item --> Item { has gap: int = 0, reason: str = \"\"; }","pb2/model.jac:34: edge MemberOf: Person --> Team {}","pb2/model.jac:38: edge Helps: Person --> Task {}"],"Named edges per relation, data on the edge."),
"G3":r("pass",["pb2/model.jac:26: node Task(Item) {","pb2/model.jac:30: node Approval(Item) {}","pb2/model.jac:32: node Milestone(Item) {}"],"Three node subtypes (kind_of/duration branch on isinstance, but the types are distinct)."),
"G4":r("partial",["pb2/impl/model.impl.jac:177: for it in items() {","pb2/impl/model.impl.jac:178: if lead_of(it) is who {","pb2/impl/model.impl.jac:180: } elif who in helpers_of(it) {","pb2/impl/main.impl.jac:470: n = len([1 for (it, role) in roles_of(m) if role == \"lead\" and not is_done(it)]);"],"Counted: roles_of scans every item to find a person's roles instead of [who ->:Leads:->] etc.; used by show person and show team. Name lookups are queries (model.impl:39, listed, not counted)."),
"G5":r("pass",["pb2/impl/chains.impl.jac:46: impl Spread.step with Item entry {","pb2/impl/chains.impl.jac:60: impl FirstUnowned.step with Item entry {","pb2/impl/chains.impl.jac:1: impl PathFinder.step with Item entry {","pb2/impl/chains.impl.jac:119: back = wait_path(w.other, it);"],"All search, stop-early and loop finding is walkers (find_loops calls the PathFinder walker). Not counted: done_in (model.impl:111, milestone status), topo_order (schedule.impl:80, ordering)."),
"G6":r("pass",["pb2/impl/chains.impl.jac:51: if jid(n) not in self.seen {","pb2/impl/chains.impl.jac:8: if jid(nxt) not in self.seen {"]),
"G7":r("pass",["pb2/impl/chains.impl.jac:77: return (it spawn Spread(forward=False)).found;","pb2/impl/chains.impl.jac:95: return (it spawn FirstUnowned()).found;"]),
"G8":r("pass",["pb2/impl/model.impl.jac:19: found = [root --> [?:Project]];","pb2/impl/model.impl.jac:39: found = [root --> [?:Item, name == called]];","pb2/impl/store.impl.jac:308: target = item_named(target_name);"],"Top nodes under root, found by query, also while loading."),
"G9":r("pass",["pb2/schedule.jac:5: obj Calendar {","pb2/schedule.jac:13: obj Slot {"],G9n),
}
apps["pb3"]={
"C1":C1,
"C2":r("pass",["pb3/cli.jac:23: def run(argv: list[str]) -> int;","pb3/impl/cli.impl.jac:221: impl run(argv: list[str]) -> int {"],"Only declarations in modules; every body in impl/."),
"C3":r("pass",["pb3/archwire.jac:2: main | cli | schedule | chains | store | model;","pb3/archwire.jac:12: cli ++> main { run }","pb3/archwire.jac:44: store ++> chains { is_done, lead_of, approver_of }"],"Six ordered layers with named import rules."),
"C4":r("pass",["pb3/schedule.jac:13: obj Slot {","pb3/schedule.jac:26: obj Schedule {"],"No class. Dicts only at the JSON edge and as lookup tables."),
"C5":r("pass",["pb3/main.jac:4: with entry:__main__ { sys.exit(run(sys.argv[1:])); }","pb3/impl/cli.impl.jac:221: impl run(argv: list[str]) -> int {"],"Named run, not main; passes by the stated standard."),
"C6":r("pass",["pb3/test/chains.test.jac: test \"many items waiting on one item are each listed once\"","pb3/test/schedule.test.jac: test \"a loop is refused by name, not scheduled\""],"26 test blocks over chains, schedule, loops, CLI."),
"C7":C7,
"C8":r("pass",["pb3/impl/cli.impl.jac:1: impl build_parser -> any { ... argparse.ArgumentParser(","pb3/impl/cli.impl.jac:710: (name, plus, amount) = text.rpartition(\"+\");","pb3/impl/store.impl.jac:269: os.replace(tmp, path);"],"argparse, datetime, json, os used."),
"G1":r("pass",["pb3/model.jac:41: edge Waits: Item --> Item {","pb3/model.jac:52: edge Member: Team --> Person {}"],"No id fields on nodes (PathTo.target is a jid on a walker, not a node)."),
"G2":r("pass",["pb3/model.jac:41: edge Waits: Item --> Item { has gap: int = 0, reason: str = \"\"; }","pb3/model.jac:46: edge Leads: Person --> Task {}"],"Named edges per relation, data on the edge."),
"G3":r("pass",["pb3/model.jac:19: node Task(Item) {","pb3/model.jac:25: node Approval(Item) {","pb3/model.jac:29: node Milestone(Item) {"],"Three node subtypes with overridden kind."),
"G4":r("partial",["pb3/impl/cli.impl.jac:608: for i in all_items() {","pb3/impl/cli.impl.jac:612: for (p, role) in people_on(i) {","pb3/impl/cli.impl.jac:613: if p.name == who.name {","pb3/impl/cli.impl.jac:631: n = len([i for i in [m ->:Leads:->] if not is_done(i)]);"],"Counted: show person scans every item and its people to find one person's roles instead of [who ->:Leads:->] etc. Team view uses an edge ref. Name lookups are queries (listed, not counted)."),
"G5":r("partial",["pb3/impl/chains.impl.jac:5: impl Reach.at_item with Item entry {","pb3/impl/chains.impl.jac:42: impl FindUnowned.at_item with Item entry {","pb3/impl/chains.impl.jac:130: stack: list[Item] = [first];","pb3/impl/chains.impl.jac:131: pending: list[list[Item]] = [by_name([first ->:Waits:->])];","pb3/impl/chains.impl.jac:133: while stack {"],"blocked-by, impact, unowned and loop-on-add are walkers. Counted: find_loops is a hand-written stack DFS over [n ->:Waits:->] (search for loops). Not counted: done_within (store.impl:402, milestone status), open_order (schedule.impl:62, ordering)."),
"G6":r("pass",["pb3/impl/chains.impl.jac:10: if jid(n) not in self.steps {","pb3/impl/chains.impl.jac:88: if jid(n) not in self.came_from {"]),
"G7":r("pass",["pb3/impl/chains.impl.jac:20: w = i spawn Reach(forward=True, steps={jid(i): 0});","pb3/impl/chains.impl.jac:21: return nearest_first([(n, w.steps[jid(n)]) for n in w.found]);"]),
"G8":r("pass",["pb3/impl/store.impl.jac:310: found = [root --> [?:Plan]];","pb3/impl/store.impl.jac:330: found = [root --> [?:Item, name == called]];","pb3/impl/store.impl.jac:94: who = find_person(m) if isinstance(m, str) else None;"],"Top nodes under root, found by query, also while loading."),
"G9":r("pass",["pb3/schedule.jac:4: obj Calendar {","pb3/schedule.jac:13: obj Slot {"],G9n),
}
apps["pb4"]={
"C1":C1,
"C2":r("pass",["pb4/plan.jac:56: def parse_date(text: str) -> date;","pb4/impl/plan.impl.jac:1: impl parse_date(text: str) -> date {"],"Only declarations in modules; every body in impl/."),
"C3":r("pass",["pb4/archwire.jac:2: main | views | schedule | chains | check | plan;","pb4/archwire.jac:68: check ++> main { raw_problems }","pb4/archwire.jac:85: schedule ++> views { Schedule, critical, ... }"],"Six ordered layers with named import rules."),
"C4":r("pass",["pb4/chains.jac:3: obj Step { has item: Item, steps: int; }","pb4/schedule.jac:14: obj Slot {"],"No class. Dicts only at the JSON edge and as lookup tables."),
"C5":r("pass",["pb4/main.jac:35: with entry:__main__ { sys.exit(run(sys.argv[1:])); }","pb4/impl/main.impl.jac:377: impl run(argv: list[str]) -> int {"],"Named run, not main; passes by the stated standard."),
"C6":r("pass",["pb4/chains.test.jac: test \"every chain question ends on a plan file that has loops\"","pb4/schedule.test.jac: test \"a plan with a loop has no schedule, and says which loop\""],"26 test blocks over chains, schedule, loops, check, plan."),
"C7":C7,
"C8":r("pass",["pb4/impl/main.impl.jac:9: p = argparse.ArgumentParser(","pb4/impl/main.impl.jac:421: (called, plus, more) = text.rpartition(\"+\");","pb4/impl/check.impl.jac:10: date.fromisoformat(v);"],"argparse, datetime, json, os used."),
"G1":r("pass",["pb4/plan.jac:51: edge Waits: Item --> Item {","pb4/plan.jac:37: edge HasItem: Plan --> Item {}"],"No id fields on nodes."),
"G2":r("pass",["pb4/plan.jac:51: edge Waits: Item --> Item { has gap: int = 0, reason: str = \"\"; }","pb4/plan.jac:43: edge Member: Team --> Person {}","pb4/plan.jac:45: edge Leads: Person --> Task {}"],"Named edges per relation, data on the edge; ownership under Plan by named Has* edges."),
"G3":r("pass",["pb4/plan.jac:29: node Task(Item) {","pb4/plan.jac:33: node Approval(Item) {}","pb4/plan.jac:35: node Milestone(Item) {}"],"Three node subtypes (kind_of/duration branch on isinstance, but the types are distinct)."),
"G4":r("partial",["pb4/impl/views.impl.jac:134: for i in items_of(plan) {","pb4/impl/views.impl.jac:140: if p in [i <-:Leads:<-] {","pb4/impl/views.impl.jac:145: } elif isinstance(i, Approval) and p in [i <-:Approves:<-] {","pb4/impl/views.impl.jac:163: leading = [i for i in [p ->:Leads:->] if not is_done(i)];"],"Counted: show person scans every item and tests membership instead of [p ->:Leads:->] etc. Team view uses an edge ref. Name lookups are queries (listed, not counted)."),
"G5":r("pass",["pb4/impl/chains.impl.jac:1: impl Chain.step with Item entry {","pb4/impl/chains.impl.jac:15: impl Unowned.look with Item entry {","pb4/impl/chains.impl.jac:36: impl Trace.follow with Item entry {","pb4/impl/chains.impl.jac:120: loop = path_between(i, i);"],"All search, stop-early and loop finding is walkers (find_loops uses Trace/Chain). Not counted: done_within (plan.impl:167, milestone status), open_order (schedule.impl:20, ordering)."),
"G6":r("pass",["pb4/impl/chains.impl.jac:6: if jid(n) not in self.dist {","pb4/impl/chains.impl.jac:39: if jid(n) not in self.parent {"]),
"G7":r("pass",["pb4/impl/chains.impl.jac:52: w = i spawn Chain(forward=True, dist={jid(i): 0});","pb4/impl/chains.impl.jac:53: return w.found;"]),
"G8":r("partial",["pb4/impl/plan.impl.jac:263: plan = root ++> Plan(project=..., start=...);","pb4/impl/plan.impl.jac:55: found = [plan ->:HasItem:-> [?:Item, name == called]];","pb4/impl/plan.impl.jac:265: people: dict[str, Person] = {};","pb4/impl/plan.impl.jac:288: items: dict[str, Item] = {};","pb4/impl/plan.impl.jac:320: if lead in people { people[lead] +>:Leads:+> it; }"],"Commands find nodes by query from the Plan under root. Counted: build_plan keeps its own name-to-node dicts for people and items while loading instead of querying (pb1-pb3 query here)."),
"G9":r("pass",["pb4/schedule.jac:4: obj Calendar {","pb4/schedule.jac:14: obj Slot {"],G9n),
}
order=["C1","C2","C3","C4","C5","C6","C7","C8","G1","G2","G3","G4","G5","G6","G7","G8","G9"]
for a,rules in apps.items():
    assert list(rules)==order
    json.dump({"app":a,"rules":rules},open(D+f"score-{a}.json","w"),indent=2)
for k in order: print(k, *[apps[a][k]["verdict"] for a in apps])

import json, sys
out = "/private/tmp/claude-501/s/974061203881/scratchpad/blind4/"
def R(v, ev, note=""): return {"verdict": v, "evidence": ev, "note": note}
C1 = R("na", [], "Not run, per instructions.")
PERSIST = " Persistence is a hand-written JSON save/load of the graph in all four builds; noted, not counted."
apps = {}
apps["pk1"] = {
 "C1": C1,
 "C2": R("pass", ["garden.jac:99: def tidy(name: str) -> str;", "impl/garden.impl.jac:1: impl tidy(name: str) -> str {"], "Every module holds declarations only; bodies in impl/*.impl.jac. Test helpers not scored."),
 "C3": R("pass", ["archwire.jac:1-3: graph layers { garden | store | questions | show | assistant | main; }", "archwire.jac:11-139: graph import { garden ++> store {...} ... include ... }"], "Six layers with explicit import rules per pair."),
 "C4": R("pass", ["questions.jac:9: obj Advice { has bed: str, room_left: int, ... }", "store.jac:10: def to_data -> dict[str, any];"], "Records are objs; dicts only at the JSON file edge."),
 "C5": R("pass", ["main.jac:18: def run(argv: list[str]) -> int;", "main.jac:20-22: with entry:__main__ { sys.exit(run(sys.argv[1:])); }"], ""),
 "C6": R("pass", ["garden.test.jac:1: test \"the built-in list knows at least ten pairs\" {", "assistant.test.jac:62: test \"chat without a key says so and changes nothing\" {"], "34 test blocks across 5 files; none call the model."),
 "C7": R("pass", ["jac.toml: [llm.openai] model = \"gpt-4.1-mini\""], ""),
 "C8": R("partial", ["impl/garden.impl.jac:190-193: if other.name in seen { continue; } seen.add(other.name);", "main.jac:3: import argparse;", "assistant.jac:117-135: def assistant(...) -> Iterator[ByEvent] by llm(tools=[look_at_beds, ...], conversation=history);", "impl/assistant.impl.jac:107-118: for event in assistant(...) { if event.kind == ByEventKind.TEXT ... } except ByError as e"], "One case of comparing names where nodes could be compared: conflicts() dedups neighbours by plant name. argparse used. AI: tools passed to by llm(tools=[...]), history is list[Message], streaming via ByEvent, failures caught as ByError." + PERSIST),
 "G1": R("pass", ["garden.jac:15-30: node Bed/Plant/Planting have no id fields"], ""),
 "G2": R("pass", ["garden.jac:32-38: edge Holds: Bed --> Planting; edge Of: Planting --> Plant; edge Helps/Harms: Plant --> Plant"], ""),
 "G3": R("pass", ["garden.jac:15-30: Bed, Plant, Planting are separate node types; no kind field"], ""),
 "G4": R("partial", ["impl/questions.impl.jac:93: starts = [there for there in all_plantings() if plant_of(there) is p];"], "removing() scans every planting in every bed for the plant's plantings, which are one hop away ([p <-:Of:<-]). Name lookups use filtered queries (impl/garden.impl.jac:69, 88), so none to list."),
 "G5": R("pass", ["questions.jac:17-24: walker Spread { ... can step with Planting entry; }", "impl/questions.impl.jac:17: visit there;"], ""),
 "G6": R("pass", ["impl/questions.impl.jac:11: if jid(there) in self.seen { continue; }"], ""),
 "G7": R("pass", ["impl/questions.impl.jac:98-99: w = root spawn Spread(starts=starts); return w.found;"], ""),
 "G8": R("pass", ["impl/garden.impl.jac:53: return [root --> [?:Bed]];", "impl/garden.impl.jac:69: found = [root --> [?:Bed, name == t]];"], ""),
 "G9": R("pass", ["questions.jac:9: obj Advice", "garden.jac:42: glob BUILTIN_PLANTS: list[tuple[str, int, int]]"], "Flat data kept as obj/list."),
}
apps["pk2"] = {
 "C1": C1,
 "C2": R("pass", ["garden.jac:86: def tidy(name: str) -> str;", "impl/garden.impl.jac:1: impl tidy(name: str) -> str {"], "Bodies in impl files; the entry block's inline logic is scored under C5. Test helpers not scored."),
 "C3": R("pass", ["archwire.jac:1-3: graph layers { main | assistant | questions | store | garden; }", "archwire.jac:11-115: graph import { ... }"], ""),
 "C4": R("pass", ["questions.jac:15: obj Fit { has plant: str, verdict: str, reasons: list[str] = []; }"], "dicts only at the JSON file edge."),
 "C5": R("fail", ["main.jac:31-47: with entry:__main__ { args = build_parser().parse_args(sys.argv[1:]); path = garden_file(); try { load_garden(path); ... print(run_command(args, path)); } except UnknownName as e { fail(str(e), 1); } ... }", "impl/main.impl.jac:196-199: impl fail(message: str, status: int) { ...; sys.exit(status); }"], "No main(argv) -> int: the command-line logic sits in the entry block, errors exit from a helper, and the success path returns no status."),
 "C6": R("pass", ["garden.test.jac:1: test \"a new garden has the built-in plants and at least ten pairs\" {", "main.test.jac:12: test \"a wrong command line is status 2\" {"], "32 test blocks across 5 files; none call the model."),
 "C7": R("pass", ["jac.toml: [llm.openai] model = \"gpt-5.4-mini\""], ""),
 "C8": R("pass", ["main.jac:3: import argparse;", "impl/garden.impl.jac:256: mine = [p for p in plantings_in(bed) if plant_of(p) == plant];", "assistant.jac:113-132: glob TOOLS: list[ByTool] = [...]; def reply(...) -> Iterator[ByEvent] by llm(tools=TOOLS, conversation=history);", "impl/assistant.impl.jac:87-97: for event in reply(...) { if event.kind == ByEventKind.TEXT ... } except ByError as e"], "Nodes compared as nodes; argparse used. AI: tools passed to by llm(tools=TOOLS), history list[Message], ByEvent streaming, ByError caught. Module-level mutable globs garden_path/turn/warned (assistant.jac:8-10) noted, not a rule." + PERSIST),
 "G1": R("pass", ["garden.jac:6-21: node Plant/Bed/Planting have no id fields"], ""),
 "G2": R("pass", ["garden.jac:23-29: edge Holds, Of, Helps, Harms"], "link(kind) only picks which named edge to make."),
 "G3": R("pass", ["garden.jac:6-21: separate node types; no kind field"], ""),
 "G4": R("partial", ["impl/questions.impl.jac:178: starts = [p for p in all_plantings() if plant_of(p) == plant];", "impl/questions.impl.jac:40-50: for p in all_plants() { for q in [p ->:Helps:->] { if p in picked or q in picked {...} } ... }"], "affected_by() scans every planting for a plant's plantings (one hop: [plant <-:Of:<-]); pairs_text(plant) scans every plant for one plant's pairs (one hop each way). Listed, not counted (find by name loops): impl/garden.impl.jac:31-41 find_bed, impl/garden.impl.jac:56-61 find_plant."),
 "G5": R("pass", ["questions.jac:21-27: walker Affected { ... can spread with Planting entry; }", "impl/questions.impl.jac:66: visit other;"], ""),
 "G6": R("pass", ["impl/questions.impl.jac:62: if plant_of(other) in helped and jid(other) not in self.seen {"], ""),
 "G7": R("pass", ["impl/questions.impl.jac:187-191: w = Affected(...); for s in starts { s spawn w; } return w;", "impl/questions.impl.jac:197: if not w.found {"], ""),
 "G8": R("pass", ["impl/garden.impl.jac:22: return [root --> [?:Bed]];"], ""),
 "G9": R("pass", ["questions.jac:15: obj Fit"], ""),
}
apps["pk3"] = {
 "C1": C1,
 "C2": R("pass", ["garden.jac:95: def set_today(day: str);", "impl/garden.impl.jac:1: impl set_today(day: str) {"], ""),
 "C3": R("pass", ["archwire.jac:1-3: graph layers { garden | questions | show | assistant | main; }", "archwire.jac:11-106: graph import { ... }"], ""),
 "C4": R("pass", ["questions.jac:5: obj Fit {...}", "questions.jac:11: obj BedAdvice {...}"], "dicts only at the JSON file edge."),
 "C5": R("pass", ["main.jac:15: def main(argv: list[str]) -> int;", "main.jac:17-19: with entry:__main__ { sys.exit(main(sys.argv[1:])); }"], ""),
 "C6": R("pass", ["garden.test.jac / questions.test.jac / main.test.jac / assistant.test.jac: test blocks", "main.test.jac:4: test \"the plain commands keep the garden between runs\" {"], "31 test blocks across 4 files; none call the model."),
 "C7": R("pass", ["jac.toml: [llm.openai] model = \"gpt-5.4-mini\" timeout = 120 retries = 2"], ""),
 "C8": R("partial", ["impl/garden.impl.jac:170: if a.name == b.name {", "impl/questions.impl.jac:4: if not self.bed_name or bed_of(pl).name == self.bed_name {", "impl/questions.impl.jac:21: if jid(bed_of(pl)) == jid(b) and jid(pl) not in self.seen {", "impl/questions.impl.jac:48-49: and other.name not in fit.friends and other.name != p.name", "impl/garden.impl.jac:213: if (harms(p, other) or harms(other, p)) and other.name not in found {", "assistant.jac:111-113: def converse(...) -> Iterator[ByEvent] by llm(tools=TOOLS, conversation=history, system_prompt=RULES);", "impl/assistant.impl.jac:119-130: ByEventKind.TEXT ... except ByError as e"], "Several places compare names (or jids) where the nodes could be compared: add_pair self-check, the walker carries a bed name instead of the bed, same-bed check by jid, friend/foe dedup by name. argparse used. AI: tools passed to by llm(tools=TOOLS), history list[Message], ByEvent streaming, ByError caught. No @reads on read-only tools (not a rule)." + PERSIST),
 "G1": R("pass", ["garden.jac:18-23: node Planting { has num: int, ... }"], "num is the planting's own sequence number, not a link; not counted."),
 "G2": R("pass", ["garden.jac:29-35: edge Helps, Harms, Holds, Grows"], ""),
 "G3": R("pass", ["garden.jac:7-27: separate node types; no kind field"], ""),
 "G4": R("partial", ["impl/show.impl.jac:31: lines = [f\"{a} {rel} {b}\" for (a, rel, b) in pairs() if not only or only in (a, b)];", "impl/garden.impl.jac:196-206: pairs() walks every plant's Helps/Harms edges"], "show_pairs(plant) builds every pair of every plant, then filters by name, for one plant's pairs (one hop each way). The removal start uses the edge ([here <-:Grows:<-], impl/questions.impl.jac:3). Listed, not counted (find by name/number loops): impl/garden.impl.jac:54-59 bed_named, 73-78 plant_named, 101-105 find_planting, 125-129 add_bed, 151-155 add_plant."),
 "G5": R("pass", ["questions.jac:19-28: walker Affected { can from_plant with Plant entry; can spread with Planting entry; }", "impl/questions.impl.jac:29: visit reached;"], ""),
 "G6": R("pass", ["impl/questions.impl.jac:21: ... and jid(pl) not in self.seen {"], ""),
 "G7": R("pass", ["impl/questions.impl.jac:75: return find_plant(name) spawn Affected(bed_name=only);", "impl/show.impl.jac:101: if not w.found {"], ""),
 "G8": R("pass", ["impl/garden.impl.jac:20: return sorted([root --> [?:Bed]], ...);", "impl/garden.impl.jac:110: found = [root --> [?:Counter]];"], ""),
 "G9": R("partial", ["garden.jac:25-27: node Counter { has next_num: int = 1; }", "impl/garden.impl.jac:109-115: impl counter -> Counter { ... return root ++> Counter(); }"], "A node holding a single counter with no relationships; the value is also written to and read from the JSON file."),
}
apps["pk4"] = {
 "C1": C1,
 "C2": R("pass", ["garden.jac:92: def default_path -> str;", "impl/garden.impl.jac:1: impl default_path -> str {"], "Test helpers not scored."),
 "C3": R("pass", ["archwire.jac:1-3: graph layers { main | assistant | questions | garden; }", "archwire.jac:11-82: graph import { ... }"], ""),
 "C4": R("pass", ["questions.jac:5: obj Fit { has plant: str, friends: list[str] = []; }"], "dicts only at the JSON file edge."),
 "C5": R("pass", ["main.jac:13: def run(argv: list[str], path: str) -> int;", "main.jac:15-17: with entry:__main__ { sys.exit(run(sys.argv[1:], default_path())); }"], "argv in, int status out to sys.exit; extra path argument does not matter."),
 "C6": R("pass", ["assistant.test.jac:20: test \"every action is a tool, and only the reading ones may run together\" {"], "30 test blocks across 4 files; none call the model."),
 "C7": R("pass", ["jac.toml: [llm.openai] model = \"gpt-5.4-mini\" timeout = 120 retries = 2"], ""),
 "C8": R("pass", ["main.jac:3: import argparse;", "impl/garden.impl.jac:262: if a is b {", "impl/garden.impl.jac:307: if plant_of(p) is plant {", "assistant.jac:136-138: def converse(...) -> Iterator[ByEvent] by llm(tools=TOOLS, conversation=history, system_prompt=RULES);", "impl/assistant.impl.jac:182-191: ByEventKind.TEXT ... except ByError as e"], "Nodes compared with `is`; argparse used. AI: tools passed to by llm(tools=TOOLS), history list[Message], ByEvent streaming, ByError caught." + PERSIST),
 "G1": R("pass", ["garden.jac:7-22: node Plant/Bed/Planting have no id fields"], ""),
 "G2": R("pass", ["garden.jac:24-30: edge Helps, Harms, Holds, Grows"], ""),
 "G3": R("pass", ["garden.jac:7-22: separate node types; no kind field"], ""),
 "G4": R("partial", ["impl/questions.impl.jac:166: starts = [p for p in all_plantings() if plant_of(p) is plant];"], "affected_by() scans every planting for a plant's plantings (one hop: [plant <-:Grows:<-]). describe_pairs uses edge refs both ways (impl/garden.impl.jac:378-389). Listed, not counted (find by name loops): impl/garden.impl.jac:116-120 find_bed, 137-143 plant_or_none, 213-217 add_bed, 251-255 add_plant."),
 "G5": R("pass", ["questions.jac:10-20: walker Affected { can begin with Root entry; can at_planting with Planting entry; }", "impl/questions.impl.jac:19: visit helped;"], ""),
 "G6": R("pass", ["impl/questions.impl.jac:6-9: if jid(here) in self.seen { skip; } self.seen.add(jid(here));"], ""),
 "G7": R("pass", ["impl/questions.impl.jac:171: return root spawn Affected(removing=plant, starts=starts);", "impl/questions.impl.jac:182: if not walk.found {"], ""),
 "G8": R("pass", ["impl/garden.impl.jac:108: return [root --> [?:Bed]];"], ""),
 "G9": R("pass", ["questions.jac:5: obj Fit"], ""),
}
order = ["C1","C2","C3","C4","C5","C6","C7","C8","G1","G2","G3","G4","G5","G6","G7","G8","G9"]
for k, v in apps.items():
    assert list(v) == order, k
    json.dump({"app": k, "rules": v}, open(out + f"score-{k}.json", "w"), indent=2)
print("|rule|" + "|".join(apps) + "|")
for r in order:
    print(f"|{r}|" + "|".join(apps[a][r]["verdict"] for a in apps) + "|")

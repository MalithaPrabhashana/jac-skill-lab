import json, sys
out = sys.argv[1]
P="pass"; PA="partial"; F="fail"; NA="na"
def r(v, ev, note): return {"verdict": v, "evidence": ev, "note": note}
C1 = r(NA, [], "Not run, by instruction.")
AI = "tools=TOOLS passed to by llm; history list[Message] via conversation=; streaming via ByEvent/ByEventKind.TEXT; ByError caught."
S = {}
S["pk1"] = {
 "C1": C1,
 "C2": r(P, ["garden.jac:57: def beds -> list[Bed];", "impl/garden.impl.jac:76: impl beds -> list[Bed] {"], "All modules declare; every body is in impl/*.impl.jac."),
 "C3": r(P, ["archwire.jac:2: main | cli | assistant | questions | views | garden;", "archwire.jac:12: cli ++> main { run }"], "Six ordered layers with explicit per-symbol import edges."),
 "C4": r(P, ["garden.jac:39: obj Clash {", "questions.jac:4: obj WaterDue {", "impl/garden.impl.jac:329: data: dict[str, any] = json.load(f);"], "Records are objs; dicts only at the JSON file edge."),
 "C5": r(P, ["main.jac:5: sys.exit(run(sys.argv[1:]));", "cli.jac:14: def run(argv: list[str]) -> int;"], "argv in, int status to sys.exit from with entry:__main__."),
 "C6": r(P, ["garden.test.jac: 13 test blocks", "cli.test.jac: 7 test blocks"], "30 test blocks across 4 files; assistant tests call tool functions, not the model."),
 "C7": r(P, ["jac.toml:10: [llm.openai]", "jac.toml:11: model = \"gpt-5.4-mini\""], "Model declared in jac.toml; none in code."),
 "C8": r(PA, ["impl/garden.impl.jac:146: seen: set[str] = set();", "impl/garden.impl.jac:149: if other.name in seen {", "impl/cli.impl.jac:3: p = argparse.ArgumentParser(", "impl/assistant.impl.jac:122: } except ByError as e {"], "argparse used; " + AI + " One name comparison where nodes could be compared: clashes() dedupes neighbours by plant name instead of by node."),
 "G1": r(P, ["garden.jac:25: node Planting { has count: int, planted: str, watered: str; }"], "No id fields on nodes; all links are edges."),
 "G2": r(P, ["garden.jac:31: edge Holds: Bed --> Planting {}", "garden.jac:35: edge Helps: Plant --> Plant {}", "garden.jac:37: edge Harms: Plant --> Plant {}"], "Named edges Holds/Of/Helps/Harms; root ++> only for top nodes."),
 "G3": r(P, ["garden.jac:14: node Bed", "garden.jac:19: node Plant", "garden.jac:25: node Planting"], "No kind field on any node type."),
 "G4": r(PA, ["impl/questions.impl.jac:95: for b in chosen {", "impl/questions.impl.jac:96: starts.extend([p for p in plantings_in(b) if plant_of(p) is kind]);", "impl/garden.impl.jac:291: for b in chosen { for p in plantings_in(b) { if kind is None or plant_of(p) is kind {"], "Plantings of a plant (one hop, [kind <-:Of:<-]) found by scanning every bed's plantings with an if, in affected_by_removing and record_watering. Name lookups use query filters (impl/garden.impl.jac:94, 112): listed, not counted."),
 "G5": r(P, ["questions.jac:39: walker HelpChain {", "impl/questions.impl.jac:19: visit q;"], "Unknown-depth help chain is a walker."),
 "G6": r(P, ["impl/questions.impl.jac:12: if jid(q) in self.seen {", "impl/questions.impl.jac:17: self.seen.add(jid(q));"], "Visited set by jid."),
 "G7": r(P, ["impl/questions.impl.jac:102: walk = root spawn HelpChain(starts=starts);", "impl/questions.impl.jac:103: return walk.found;"], "Result in walker field read by spawner."),
 "G8": r(P, ["impl/garden.impl.jac:174: return root ++> Bed(name=wanted, capacity=capacity);", "impl/garden.impl.jac:94: found = [root --> [?:Bed]][?name == wanted];"], "Beds and plants hang off root, found by query."),
 "G9": r(P, ["questions.jac:4: obj WaterDue {", "impl/garden.impl.jac:1: impl builtin_plants -> list[tuple[str, int, int]] {"], "Answers and seed data are objs/lists, not nodes."),
}
S["pk2"] = {
 "C1": C1,
 "C2": r(P, ["garden.jac:117: def find_bed(name: str) -> Bed;", "impl/garden.impl.jac:151: impl find_bed(name: str) -> Bed {"], "All bodies in impl files."),
 "C3": r(P, ["archwire.jac:2: main | garden | questions | assistant;", "archwire.jac:71: questions ++> main | assistant { water_text, harvest_text, fits_text, affected_text }"], "Four ordered layers with per-symbol import edges."),
 "C4": r(P, ["impl/garden.impl.jac:76: impl to_data -> dict[str, any] {", "questions.jac:13: def needs_water -> list[Planting];"], "No class; dicts only for the JSON file; answers returned as nodes and text."),
 "C5": r(P, ["main.jac:25: sys.exit(run(sys.argv[1:], os.getcwd()));", "main.jac:20: def run(argv: list[str], folder: str) -> int;"], "argv in, int status to sys.exit from with entry:__main__."),
 "C6": r(P, ["garden.test.jac: 9 test blocks", "main.test.jac: 5 test blocks"], "25 test blocks; assistant tests call tools directly, not the model."),
 "C7": r(P, ["jac.toml:10: [llm.openai]", "jac.toml:11: model = \"gpt-5.4-mini\""], "Model declared in jac.toml."),
 "C8": r(F, ["impl/garden.impl.jac:185: return len([a ->:Helps:-> [?:Plant, name == b.name]]) > 0;", "impl/garden.impl.jac:189: return len([a ->:Harms:-> [?:Plant, name == b.name]]) > 0;", "impl/garden.impl.jac:253: if first.name == second.name {", "impl/garden.impl.jac:298: mine = [p for p in plantings_in(bed) if plant_of(p).name == kind.name];", "impl/garden.impl.jac:327: mine = [p for p in mine if plant_of(p).name == kind.name];", "impl/questions.impl.jac:94: starts = [p for p in starts if plant_of(p).name == kind.name];", "impl/questions.impl.jac:14: return [q for q in plantings_in(bed_of(p)) if q.id != p.id and helps(mine, plant_of(q))];", "impl/garden.impl.jac:288: p = Planting(id=next_id, count=count, planted=when, watered=when);"], "argparse used; " + AI + " But names are compared where nodes could be, throughout the core helpers (helps/harms, add_pair, uproot, water_bed, affected), and a hand-kept planting id counter (glob next_id) is used to tell plantings apart where node identity would do."),
 "G1": r(P, ["garden.jac:25: has id: int,"], "Planting.id is the planting's own sequence number, not a link: not counted. No link ids on nodes."),
 "G2": r(P, ["garden.jac:31: edge Holds: Bed --> Planting {}", "garden.jac:35: edge Helps: Plant --> Plant {}", "garden.jac:37: edge Harms: Plant --> Plant {}"], "Named edges; root ++> only for top nodes."),
 "G3": r(P, ["garden.jac:13: node Bed", "garden.jac:18: node Plant", "garden.jac:24: node Planting"], "No kind field on node types (link()'s kind string picks an edge type, not a node kind)."),
 "G4": r(PA, ["impl/questions.impl.jac:89: starts = all_plantings();", "impl/questions.impl.jac:94: starts = [p for p in starts if plant_of(p).name == kind.name];"], "Plantings of a plant (one hop, [kind <-:Of:<-]) found by scanning every planting with an if. Name lookups by loop listed, not counted: impl/garden.impl.jac:153-162 (find_bed), 217 (add_bed)."),
 "G5": r(P, ["questions.jac:3: walker Spread {", "impl/questions.impl.jac:9: visit [q for q in helped_by(here) if q.id not in self.seen];"], "Unknown-depth help chain is a walker."),
 "G6": r(P, ["impl/questions.impl.jac:2: if here.id in self.seen {", "impl/questions.impl.jac:5: self.seen.append(here.id);"], "Visited record kept (by planting id)."),
 "G7": r(P, ["impl/questions.impl.jac:101: s spawn w;", "impl/questions.impl.jac:103: return w.found;"], "Result in walker field read by spawner."),
 "G8": r(P, ["impl/garden.impl.jac:223: root ++> bed;", "impl/garden.impl.jac:120: return [root --> [?:Bed]];", "impl/garden.impl.jac:177: for p in [root --> [?:Plant, name == t]] {"], "Top nodes under root, found by query."),
 "G9": r(P, ["garden.jac:44: glob BUILT_IN_PLANTS: list[tuple[str, int, int]] = ["], "Flat seed data stays in lists."),
}
S["pk3"] = {
 "C1": C1,
 "C2": r(P, ["garden.jac:121: def find_bed(g: Garden, called: str) -> Bed;", "impl/garden.impl.jac:78: impl find_bed(g: Garden, called: str) -> Bed {"], "All bodies in impl files."),
 "C3": r(P, ["archwire.jac:2: main | assistant | display | questions | garden;", "archwire.jac:57: questions ++> main { needs_water, ready_to_harvest, what_fits, affected_by }"], "Five ordered layers with per-symbol import edges."),
 "C4": r(P, ["garden.jac:44: obj PlantingView {", "garden.jac:52: obj BedView {", "questions.jac:22: obj BedFit {"], "Typed view objs throughout; dicts only for the JSON file."),
 "C5": r(P, ["main.jac:18: sys.exit(run(sys.argv[1:], GARDEN_FILE));", "main.jac:13: def run(argv: list[str], path: str) -> int;"], "argv in, int status to sys.exit from with entry:__main__."),
 "C6": r(P, ["garden.test.jac: 13 test blocks", "questions.test.jac: 8 test blocks"], "35 test blocks; the chat test uses the no-key path only."),
 "C7": r(P, ["jac.toml:10: [llm.openai]", "jac.toml:11: model = \"gpt-5.4-mini\""], "Model declared in jac.toml."),
 "C8": r(PA, ["impl/garden.impl.jac:230: {plant_of(x).name: plant_of(x) for x in [b ->:Holds:->]}.values(),", "impl/questions.impl.jac:64: there = {plant_of(x).name: plant_of(x) for x in [b ->:Holds:->]};", "impl/questions.impl.jac:67: if p.name in there {", "impl/main.impl.jac:2: p = argparse.ArgumentParser(", "impl/assistant.impl.jac:118: } except ByError as e {"], "argparse used; " + AI + " Neighbours are deduped and matched by name (dict keyed by plant name) where the nodes could be compared, in harmed_neighbours and what_fits; elsewhere nodes are compared directly."),
 "G1": r(P, ["garden.jac:30: node Planting { has count: int, planted: str, watered: str = \"\"; }"], "No id fields on nodes."),
 "G2": r(P, ["garden.jac:36: edge Holds: Bed --> Planting {}", "garden.jac:40: edge Helps: Plant --> Plant {}", "garden.jac:42: edge Harms: Plant --> Plant {}"], "Named edges; plain ++> only from Garden to top nodes."),
 "G3": r(P, ["garden.jac:17: node Garden {}", "garden.jac:19: node Bed", "garden.jac:24: node Plant", "garden.jac:30: node Planting"], "No kind field on node types."),
 "G4": r(PA, ["impl/questions.impl.jac:97: for b in beds {", "impl/questions.impl.jac:98: starts.extend([x for x in [b ->:Holds:->] if plant_of(x) == p]);"], "Plantings of a plant (one hop, [p <-:Of:<-]) found by scanning every bed's plantings with an if. Name lookups by loop listed, not counted: impl/garden.impl.jac:80 (find_bed), 173 (add_bed)."),
 "G5": r(P, ["questions.jac:30: walker Affected {", "impl/questions.impl.jac:11: visit [x for x in [bed_of(here) ->:Holds:->] if plant_of(x) in helped];"], "Unknown-depth help chain is a walker."),
 "G6": r(P, ["impl/questions.impl.jac:3: if key in self.seen {", "impl/questions.impl.jac:6: self.seen.add(key);"], "Visited set by jid."),
 "G7": r(P, ["impl/questions.impl.jac:102: s spawn w;", "impl/questions.impl.jac:104: return [view(x) for x in w.found];"], "Result in walker field read by spawner."),
 "G8": r(F, ["assistant.jac:9: glob GARDEN: Garden = Garden(),", "impl/garden.impl.jac:19: g = Garden();", "impl/garden.impl.jac:2: g = Garden();", "impl/assistant.impl.jac:2: GARDEN = load_garden(path);", "impl/main.impl.jac:139: g = load_garden(path);"], "The graph hangs off a free-standing Garden holder node that is never connected to root; the assistant keeps it in a glob and the CLI passes it around as a local. Beds and plants are found under that holder, not under root."),
 "G9": r(P, ["garden.jac:71: glob BUILT_IN_PLANTS: list[tuple[str, int, int]] = [", "garden.jac:65: obj PairView {"], "Flat data stays in objs and lists."),
}
S["pk4"] = {
 "C1": C1,
 "C2": r(P, ["garden.jac:97: def find_bed(called: str) -> Bed;", "impl/garden.impl.jac:15: impl find_bed(called: str) -> Bed {"], "All bodies in impl files."),
 "C3": r(P, ["archwire.jac:2: garden | questions | views | assistant | main;", "archwire.jac:57: questions ++> views { needs_water, ready_to_harvest, what_fits, removal_affects }"], "Five ordered layers with per-symbol import edges."),
 "C4": r(P, ["garden.jac:40: obj Pair {", "questions.jac:26: obj BedAdvice {", "impl/garden.impl.jac:132: data: dict[str, any] = json.loads(f.read());"], "Records are objs; dicts only at the JSON file edge (warned_at is a lookup table, not a fixed-key record)."),
 "C5": r(P, ["main.jac:20: sys.exit(run(sys.argv[1:]));", "main.jac:17: def run(argv: list[str]) -> int;"], "argv in, int status to sys.exit from with entry:__main__."),
 "C6": r(P, ["assistant.test.jac: 10 test blocks", "garden.test.jac: 11 test blocks"], "33 test blocks; the chat test uses the no-key path only."),
 "C7": r(P, ["jac.toml:10: [llm.openai]", "jac.toml:11: model = \"gpt-5.4-mini\""], "Model declared in jac.toml."),
 "C8": r(PA, ["impl/garden.impl.jac:248: seen: set[str] = set();", "impl/garden.impl.jac:251: if other.name in seen {", "impl/questions.impl.jac:81: {plant_of(p).name: plant_of(p) for p in plantings_in(bed)}.values(),", "impl/assistant.impl.jac:49: key = f\"{p.name}|{b.name}\";", "impl/main.impl.jac:2: p = argparse.ArgumentParser(", "impl/assistant.impl.jac:180: } except ByError as e {"], "argparse used; " + AI + " Names stand in for nodes in conflicts() (seen set of names), what_fits (dict keyed by name) and the confirmation table (key built from plant and bed names)."),
 "G1": r(P, ["garden.jac:26: node Planting { has count: int, planted: str, watered: str; }"], "No id fields on nodes."),
 "G2": r(P, ["garden.jac:32: edge Holds: Bed --> Planting {}", "garden.jac:34: edge Grows: Planting --> Plant {}", "garden.jac:36: edge Helps: Plant --> Plant {}"], "Named edges; root ++> only for top nodes."),
 "G3": r(P, ["garden.jac:15: node Bed", "garden.jac:20: node Plant", "garden.jac:26: node Planting"], "No kind field on node types."),
 "G4": r(P, ["impl/garden.impl.jac:54: return [p <-:Grows:<-];", "impl/questions.impl.jac:114: starts = plantings_of(plant);"], "One-hop answers use edge refs (plantings of a plant via [p <-:Grows:<-]). Name lookups by loop listed, not counted: impl/garden.impl.jac:16-26 (find_bed), 32 (find_plant), 197 (add_bed), 222 (add_plant)."),
 "G5": r(P, ["questions.jac:42: walker Ripple {", "impl/questions.impl.jac:31: visit nxt;"], "Unknown-depth help chain is a walker."),
 "G6": r(P, ["impl/questions.impl.jac:25: if jid(q) not in self.seen and plant_of(q) in helped {", "impl/questions.impl.jac:3: self.seen.add(jid(s));"], "Visited set by jid."),
 "G7": r(P, ["impl/questions.impl.jac:122: w = root spawn Ripple(starts=starts);", "impl/questions.impl.jac:123: return w.found;"], "Result in walker field read by spawner."),
 "G8": r(P, ["impl/garden.impl.jac:202: return root ++> Bed(name=name.strip(), room=room);", "impl/garden.impl.jac:8: return sorted([root --> [?:Bed]], key=lambda (b: Bed) -> str { b.name.lower() });"], "Top nodes under root, found by query."),
 "G9": r(P, ["garden.jac:48: glob BUILTIN_PLANTS: list[tuple[str, int, int]] = [", "questions.jac:5: obj Due {"], "Flat data stays in objs and lists."),
}
for app, rules in S.items():
    with open(f"{out}/score-{app}.json", "w") as f:
        json.dump({"app": app, "rules": rules}, f, indent=2)
print("ok")

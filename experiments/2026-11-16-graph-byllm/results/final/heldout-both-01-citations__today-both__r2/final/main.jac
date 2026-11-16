import from jaclang.byllm.lib { MockLLM }

enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }

glob llm = MockLLM(outputs=[Field.COMPUTING, Field.PHYSICS, Field.BIOLOGY, Field.OTHER]);

node Paper {
    has title: str;
    has abstract: str;
    has field: Field | None = None;
}

edge Cites: Paper --> Paper {
    has year: int;
}

def cite(a: Paper, b: Paper, year: int) -> None {
    a +>:Cites(year=year):+> b;
}

def classify(abstract: str) -> Field by llm();
sem classify = "Pick the research field of a paper from its abstract.";
sem classify.abstract = "The abstract text of the paper to classify.";

walker Tagger {
    has seen: set[str] = set();
    has count: int = 0;

    can tag with Paper entry {
        if jid(here) in self.seen {
            skip;
        }
        self.seen.add(jid(here));
        if here.field is None {
            here.field = classify(here.abstract);
            self.count += 1;
        }
        visit [here ->:Cites:->];
    }
}

def tag_from(start: Paper) -> int {
    result = start spawn Tagger();
    return result.count;
}

walker FieldCollector {
    has field: Field;
    has seen: set[str] = set();
    has titles: list[str] = [];

    can collect with Paper entry {
        if jid(here) in self.seen {
            skip;
        }
        self.seen.add(jid(here));
        if here.field == self.field {
            self.titles.append(here.title);
        }
        visit [here ->:Cites:->];
    }
}

def in_field(start: Paper, field: Field) -> list[str] {
    result = start spawn FieldCollector(field=field);
    return sorted(result.titles);
}

def cited_by(p: Paper) -> list[str] {
    citers = [p <-:Cites:<-];
    return sorted([c.title for c in citers]);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    targets = [p ->:Cites:year >= since:->];
    return sorted([t.title for t in targets]);
}

with entry:__main__ {
    p1 = Paper(title="Paper 1", abstract="A study on neural networks for protein folding.");
    p2 = Paper(title="Paper 2", abstract="Quantum entanglement in superconducting circuits.");
    p3 = Paper(title="Paper 3", abstract="Gene expression analysis in zebrafish.");
    p4 = Paper(title="Paper 4", abstract="A survey of citation graph visualization tools.");

    cite(p1, p2, 2020);
    cite(p2, p3, 2019);
    cite(p3, p1, 2021);
    cite(p1, p4, 2022);

    tagged = tag_from(p1);
    print(f"Tagged {tagged} papers");

    print("COMPUTING papers reachable from p1: " + str(in_field(p1, Field.COMPUTING)));
    print("Papers citing p2: " + str(cited_by(p2)));
    print("p1's refs since 2021: " + str(recent_refs(p1, 2021)));
}

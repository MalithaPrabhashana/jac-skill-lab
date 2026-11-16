import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }

node Paper {
    has title: str;
    has abstract: str;
    has field: Field | None = None;
}

edge Cites: Paper --> Paper {
    has year: int;
}

def classify(abstract: str) -> Field by llm();
sem classify = "Pick the research field of a paper from its abstract.";
sem classify.abstract = "The paper's abstract.";

walker Collect {
    has seen: list[Paper] = [];

    can step with Paper entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Cites:->];
    }
}

walker Tagger {
    has seen: list[Paper] = [];
    has tagged: int = 0;

    can step with Paper entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        if here.field is not None {
            skip;
        }
        here.field = classify(here.abstract);
        self.tagged += 1;
        visit [here ->:Cites:->];
    }
}

def cite(a: Paper, b: Paper, year: int) -> None {
    a +>:Cites(year=year):+> b;
}

def tag_from(start: Paper) -> int {
    w = Tagger();
    start spawn w;
    return w.tagged;
}

def in_field(start: Paper, field: Field) -> list[str] {
    w = Collect();
    start spawn w;
    return sorted([p.title for p in w.seen if p.field == field]);
}

def cited_by(p: Paper) -> list[str] {
    return sorted([s.title for s in [p <-:Cites:<-]]);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    return sorted([r.title for r in [p ->:Cites:year >= since:->]]);
}

with entry:__main__ {
    a = Paper(title="Cells", abstract="How cells divide.");
    b = Paper(title="Atoms", abstract="Atomic spectra.");
    cite(a, b, 2020);
    llm.outputs = [Field.BIOLOGY, Field.PHYSICS];
    print(tag_from(a), in_field(a, Field.BIOLOGY));
}

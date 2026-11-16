import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[]);

enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }

node Paper {
    has title: str;
    has abstract: str;
    has field: Field | None = None;
}

edge Cites: Paper --> Paper { has year: int; }

def cite(a: Paper, b: Paper, year: int) -> None {
    a +>:Cites(year=year):+> b;
}

def classify(abstract: str) -> Field by llm();
sem classify = "Pick the research field of a paper from its abstract.";

walker TagWalker {
    has seen: list[Paper] = [];
    has count: int = 0;
    can step with Paper entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        if here.field is None {
            here.field = classify(here.abstract);
            self.count += 1;
        }
        visit [here ->:Cites:->];
    }
}

def tag_from(start: Paper) -> int {
    w = TagWalker();
    start spawn w;
    return w.count;
}

walker CollectWalker {
    has seen: list[Paper] = [];
    can step with Paper entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:Cites:->];
    }
}

def in_field(start: Paper, field: Field) -> list[str] {
    w = CollectWalker();
    start spawn w;
    return sorted([p.title for p in w.seen if p.field == field]);
}

def cited_by(p: Paper) -> list[str] {
    return sorted([a.title for a in [p <-:Cites:<-]]);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    return sorted([b.title for b in [p ->:Cites:year >= since:->]]);
}

with entry:__main__ {
    llm.outputs = [Field.COMPUTING, Field.BIOLOGY, Field.PHYSICS];

    p1 = Paper(title="Neural Nets for Vision", abstract="A deep learning approach to image recognition.");
    p2 = Paper(title="Gene Expression Atlas", abstract="A survey of gene expression patterns in cells.");
    p3 = Paper(title="Quantum Entanglement Study", abstract="An experimental study of entangled particles.");
    p4 = Paper(title="Old Pretagged Paper", abstract="Some abstract.", field=Field.OTHER);

    cite(p1, p2, 2020);
    cite(p1, p3, 2022);
    cite(p2, p4, 2019);
    cite(p3, p1, 2021);

    tagged = tag_from(p1);
    print(tagged);

    print(in_field(p1, Field.COMPUTING));
    print(in_field(p1, Field.OTHER));

    print(cited_by(p1));
    print(recent_refs(p1, 2021));
}

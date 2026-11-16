import from jaclang.byllm.lib { MockLLM }

enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }

glob llm = MockLLM(outputs=[]);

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
sem classify.abstract = "The abstract text of the paper.";

walker Tagger {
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

walker Collector {
    has target_field: Field;
    has seen: list[Paper] = [];
    has titles: list[str] = [];

    can step with Paper entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        if here.field == self.target_field {
            self.titles.append(here.title);
        }
        visit [here ->:Cites:->];
    }
}

def tag_from(start: Paper) -> int {
    w = Tagger();
    start spawn w;
    return w.count;
}

def in_field(start: Paper, field: Field) -> list[str] {
    w = Collector(target_field=field);
    start spawn w;
    return sorted(w.titles);
}

def cited_by(p: Paper) -> list[str] {
    return sorted([q.title for q in [p <-:Cites:<-]]);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    return sorted([q.title for q in [p ->:Cites:year >= since:->]]);
}

with entry:__main__ {
    p1 = Paper(
        title="Gene Expression Patterns in Neural Development",
        abstract="We study how gene regulatory networks shape neural tissue formation."
    );
    p2 = Paper(
        title="A Survey of Quantum Error Correction",
        abstract="This paper reviews techniques for correcting errors in quantum computations."
    );
    p3 = Paper(
        title="Efficient Sorting Algorithms",
        abstract="We compare the runtime of several classic sorting algorithms.",
        field=Field.COMPUTING
    );

    cite(p1, p2, 2020);
    cite(p2, p3, 2021);
    cite(p3, p1, 2022);

    llm.outputs = [Field.BIOLOGY, Field.PHYSICS];

    tagged = tag_from(p1);
    print(tagged);
    print(p1.field);
    print(p2.field);
    print(p3.field);
    print(in_field(p1, Field.COMPUTING));
    print(cited_by(p1));
    print(recent_refs(p1, 2020));
}

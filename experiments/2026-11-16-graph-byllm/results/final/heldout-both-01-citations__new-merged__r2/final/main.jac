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

def cite(a: Paper, b: Paper, year: int) -> None {
    a +>:Cites(year=year):+> b;
}

def classify(abstract: str) -> Field by llm();
sem classify = "Pick the research field of a paper from its abstract.";
sem classify.abstract = "The abstract of the paper.";

walker Tagger {
    has seen: list[Paper] = [];
    has tagged: int = 0;

    can step with Paper entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        if here.field is None {
            here.field = classify(here.abstract);
            self.tagged += 1;
        }
        visit [here ->:Cites:->];
    }
}

def tag_from(start: Paper) -> int {
    w = Tagger();
    start spawn w;
    return w.tagged;
}

def in_field(start: Paper, field: Field) -> list[str] {
    seen: list[Paper] = [];
    stack: list[Paper] = [start];
    titles: list[str] = [];
    while len(stack) > 0 {
        cur = stack.pop();
        if cur in seen {
            continue;
        }
        seen.append(cur);
        if cur.field == field {
            titles.append(cur.title);
        }
        for n in [cur ->:Cites:->] {
            stack.append(n);
        }
    }
    return sorted(titles);
}

def cited_by(p: Paper) -> list[str] {
    return sorted([n.title for n in [p <-:Cites:<-]]);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    return sorted([n.title for n in [p ->:Cites:year >= since:->]]);
}

with entry:__main__ {
    p1 = Paper(title="A", abstract="A new neural network architecture for image recognition.");
    p2 = Paper(title="B", abstract="Measuring gravitational waves from colliding black holes.");
    p3 = Paper(title="C", abstract="Protein folding mechanisms in cellular stress response.", field=Field.BIOLOGY);
    p4 = Paper(title="D", abstract="A historical survey of economic policy in the 20th century.");

    cite(p1, p2, 2020);
    cite(p2, p3, 2019);
    cite(p3, p1, 2021);
    cite(p1, p4, 2022);

    llm.outputs = [Field.COMPUTING, Field.PHYSICS, Field.OTHER];

    tagged_count = tag_from(p1);
    print(tagged_count);

    print(in_field(p1, Field.COMPUTING));
    print(in_field(p1, Field.PHYSICS));
    print(cited_by(p1));
    print(recent_refs(p1, 2021));
}

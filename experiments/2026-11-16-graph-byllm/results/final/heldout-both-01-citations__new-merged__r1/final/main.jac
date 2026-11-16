import from jaclang.byllm.lib { MockLLM }

enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }

node Paper {
    has title: str;
    has abstract: str;
    has field: Field | None = None;
}

edge Cites: Paper --> Paper {
    has year: int;
}

glob llm = MockLLM(outputs=[]);

def cite(a: Paper, b: Paper, year: int) -> None {
    a +>:Cites(year=year):+> b;
}

def classify(abstract: str) -> Field by llm();
sem classify = "Pick the research field of a paper from its abstract.";
sem classify.abstract = "The paper's abstract.";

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
        for nxt in [cur ->:Cites:->] {
            stack.append(nxt);
        }
    }
    return sorted(titles);
}

def cited_by(p: Paper) -> list[str] {
    return sorted([c.title for c in [p <-:Cites:<-]]);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    return sorted([c.title for c in [p ->:Cites:year >= since:->]]);
}

with entry:__main__ {
    llm.outputs = [Field.COMPUTING, Field.BIOLOGY, Field.COMPUTING];

    p1 = Paper(title="Deep Learning for Vision", abstract="A survey of neural networks for image recognition.");
    p2 = Paper(title="Protein Folding Models", abstract="Predicting protein structure from sequence data.");
    p3 = Paper(title="Quantum Error Correction", abstract="Methods for correcting errors in quantum computers.");
    p3.field = Field.PHYSICS;
    p4 = Paper(title="Gene Expression Analysis", abstract="Statistical methods for RNA expression studies.");

    cite(p1, p2, 2020);
    cite(p1, p3, 2021);
    cite(p2, p4, 2019);
    cite(p4, p1, 2022);

    tagged_count = tag_from(p1);
    print(tagged_count);
    print(p1.field);
    print(p2.field);
    print(in_field(p1, Field.PHYSICS));
    print(cited_by(p1));
    print(recent_refs(p1, 2021));
}

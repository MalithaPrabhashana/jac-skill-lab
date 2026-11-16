import from jaclang.byllm.lib { MockLLM }

enum Field { BIOLOGY, PHYSICS, COMPUTING, OTHER }

glob llm = MockLLM(outputs=[Field.BIOLOGY, Field.PHYSICS, Field.COMPUTING]);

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
sem classify.abstract = "The paper's abstract text.";

walker TagWalker {
    has count: int = 0;
    has visited: set[str] = set();

    can on_paper with Paper entry {
        id = jid(here);
        if id in self.visited {
            skip;
        }
        self.visited.add(id);
        if here.field is None {
            here.field = classify(here.abstract);
            self.count += 1;
        }
        visit [here ->:Cites:->];
    }
}

def tag_from(start: Paper) -> int {
    w = start spawn TagWalker();
    return w.count;
}

def in_field(start: Paper, field: Field) -> list[str] {
    visited: set[str] = set();
    queue: list[Paper] = [start];
    titles: list[str] = [];
    while len(queue) > 0 {
        p = queue.pop(0);
        id = jid(p);
        if id in visited {
            continue;
        }
        visited.add(id);
        if p.field == field {
            titles.append(p.title);
        }
        for n in [p ->:Cites:->] {
            queue.append(n);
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
    a = Paper(
        title="Gene Editing with CRISPR",
        abstract="A study of CRISPR-based gene editing techniques in mammalian cells."
    );
    b = Paper(
        title="Quantum Entanglement Experiments",
        abstract="Experimental verification of entanglement in photon pairs."
    );
    c = Paper(
        title="Neural Network Training",
        abstract="A new optimizer for training deep neural networks faster."
    );

    cite(a, b, 2020);
    cite(b, c, 2021);
    cite(c, a, 2022);

    tagged = tag_from(a);
    print(f"papers tagged: {tagged}");
    print(f"biology papers: {in_field(a, Field.BIOLOGY)}");
    print(f"cited by b: {cited_by(b)}");
    print(f"a's refs since 2020: {recent_refs(a, 2020)}");
}

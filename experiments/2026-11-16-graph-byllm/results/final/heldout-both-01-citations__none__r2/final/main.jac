import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    '{"result": 1}',
    '{"result": 1}',
    '{"result": 1}',
    '{"result": 1}'
]);

enum Field {
    BIOLOGY,
    PHYSICS,
    COMPUTING,
    OTHER
}

node Paper {
    has title: str;
    has abstract: str;
    has field: Field | None = None;
}

edge Cites: Paper --> Paper {
    has year: int;
}

"""Pick the research field of a paper from its abstract."""
def classify(abstract: str) -> Field by llm();

def cite(a: Paper, b: Paper, year: int) -> None {
    a +>:Cites:year=year:+> b;
}

walker TagWalker {
    has count: int = 0;
    has visited: list[Paper] = [];

    can tag with Paper entry {
        if here in self.visited {
            return;
        }
        self.visited.append(here);
        if here.field is None {
            here.field = classify(here.abstract);
            self.count += 1;
        }
        visit [-->];
    }
}

def tag_from(start: Paper) -> int {
    w = TagWalker();
    start spawn w;
    return w.count;
}

def in_field(start: Paper, field: Field) -> list[str] {
    visited: list[Paper] = [];
    stack: list[Paper] = [start];
    result: list[str] = [];
    while len(stack) > 0 {
        p = stack.pop();
        if p in visited {
            continue;
        }
        visited.append(p);
        if p.field == field {
            result.append(p.title);
        }
        for n in [p -->] {
            stack.append(n);
        }
    }
    return sorted(result);
}

def cited_by(p: Paper) -> list[str] {
    result: list[str] = [];
    for n in [p <--] {
        result.append(n.title);
    }
    return sorted(result);
}

def recent_refs(p: Paper, since: int) -> list[str] {
    result: list[str] = [];
    for n in [p ->:Cites:year >= since:->] {
        result.append(n.title);
    }
    return sorted(result);
}

with entry {
    p1 = Paper(title="On the Origin of Species", abstract="A study of biological evolution.");
    p2 = Paper(title="Quantum Entanglement", abstract="A study of physics phenomena.");
    cite(p1, p2, 2020);
    print(tag_from(p1));
}

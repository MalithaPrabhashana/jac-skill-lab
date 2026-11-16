node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

def trust(a: Person, b: Person, weight: int) -> None {
    existing = [edge a ->:Trusts:-> b];
    if existing {
        existing[0].weight = weight;
    } else {
        a +>:Trusts(weight=weight):+> b;
    }
}

def weight_of(a: Person, b: Person) -> int {
    existing = [edge a ->:Trusts:-> b];
    if existing {
        return existing[0].weight;
    }
    return 0;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    sources = [p <-:Trusts:<- [?:Person]];
    result = [s.name for s in sources if weight_of(s, p) >= min_weight];
    result.sort();
    return result;
}

walker Spreader {
    has min_weight: int;
    has max_hops: int;
    has hops: dict[str, int] = {};
    has nodes: dict[str, Person] = {};

    can spread_hop with Person entry {
        h = self.hops[jid(here)];
        if h >= self.max_hops {
            return;
        }
        for tgt in [here ->:Trusts:-> [?:Person]] {
            if weight_of(here, tgt) >= self.min_weight {
                tid = jid(tgt);
                if tid not in self.hops or self.hops[tid] > h + 1 {
                    self.hops[tid] = h + 1;
                    self.nodes[tid] = tgt;
                    visit tgt;
                }
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Spreader(min_weight=min_weight, max_hops=max_hops);
    start_id = jid(start);
    w.hops[start_id] = 0;
    start spawn w;
    names: list[str] = [];
    for (nid, person) in w.nodes.items() {
        if nid != start_id {
            names.append(person.name);
        }
    }
    names.sort();
    return names;
}

def distrust_weak(p: Person, below: int) -> int {
    sources = [p <-:Trusts:<- [?:Person]];
    removed = 0;
    for s in sources {
        w = weight_of(s, p);
        if w < below {
            edges = [edge s ->:Trusts:-> p];
            del edges[0];
            removed += 1;
        }
    }
    return removed;
}

with entry {
    a = Person(name="Alice");
    b = Person(name="Bob");
    c = Person(name="Carol");
    d = Person(name="Dave");

    trust(a, b, 5);
    trust(b, c, 8);
    trust(c, a, 2);
    trust(a, d, 1);
    trust(a, b, 9);

    print(weight_of(a, b));
    print(weight_of(b, a));
    print(trusted_by(a, 1));
    print(trusted_by(b, 5));
    print(spread(a, 3, 1));
    print(spread(a, 3, 2));
    print(spread(a, 1, 10));
    print(distrust_weak(d, 5));
    print(weight_of(a, d));
}

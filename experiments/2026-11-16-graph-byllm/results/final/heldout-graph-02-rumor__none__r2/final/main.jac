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
    truster_nodes = [p <-:Trusts:<- ];
    truster_edges = [edge p <-:Trusts:<- ];
    result: list[str] = [];
    i = 0;
    for e in truster_edges {
        if e.weight >= min_weight {
            result.append(truster_nodes[i].name);
        }
        i += 1;
    }
    return sorted(result);
}

walker Spreader {
    has min_weight: int;
    has max_hops: int;
    has heard: dict[str, int] = {};

    can spread_step with Person entry {
        hop = self.heard[here.name];
        if hop < self.max_hops {
            nexts = [here ->:Trusts:weight >= self.min_weight:-> ];
            for n in nexts {
                if n.name not in self.heard {
                    self.heard[n.name] = hop + 1;
                    visit n;
                }
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Spreader(min_weight=min_weight, max_hops=max_hops);
    w.heard[start.name] = 0;
    w spawn start;
    heard_names = [n for n in w.heard.keys() if n != start.name];
    return sorted(heard_names);
}

def distrust_weak(p: Person, below: int) -> int {
    incoming_edges = [edge p <-:Trusts:<- ];
    to_remove = [e for e in incoming_edges if e.weight < below];
    count = len(to_remove);
    for e in to_remove {
        del e;
    }
    return count;
}

with entry {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");

    trust(alice, bob, 8);
    trust(bob, carol, 3);
    trust(carol, alice, 9);

    print("weight alice->bob:", weight_of(alice, bob));
    print("trusted_by bob:", trusted_by(bob, 1));
    print("spread from alice:", spread(alice, 4, 3));
    print("distrust_weak bob:", distrust_weak(bob, 5));
}

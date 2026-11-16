node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

def trust(a: Person, b: Person, weight: int) -> None {
    targets = [a ->:Trusts:->];
    edges = [edge a ->:Trusts:->];
    found = False;
    i = 0;
    for t in targets {
        if t == b {
            edges[i].weight = weight;
            found = True;
        }
        i = i + 1;
    }
    if not found {
        a +>:Trusts(weight=weight):+> b;
    }
}

def weight_of(a: Person, b: Person) -> int {
    targets = [a ->:Trusts:->];
    edges = [edge a ->:Trusts:->];
    i = 0;
    for t in targets {
        if t == b {
            return edges[i].weight;
        }
        i = i + 1;
    }
    return 0;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    return sorted([q.name for q in [p <-:Trusts:weight >= min_weight:<-]]);
}

walker Spread {
    has min_weight: int;
    has max_hops: int;
    has hops: dict[Person, int] = {};

    can step with Person entry {
        cur_hop = self.hops[here];
        if cur_hop >= self.max_hops {
            skip;
        }
        for nxt in [here ->:Trusts:weight >= self.min_weight:->] {
            if nxt not in self.hops {
                self.hops[nxt] = cur_hop + 1;
                visit nxt;
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Spread(min_weight=min_weight, max_hops=max_hops);
    w.hops[start] = 0;
    start spawn w;
    heard = [person.name for person in w.hops if person != start];
    return sorted(heard);
}

def distrust_weak(p: Person, below: int) -> int {
    n = len([edge p <-:Trusts:weight < below:<-]);
    del [edge p <-:Trusts:weight < below:<-];
    return n;
}

with entry:__main__ {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");

    trust(alice, bob, 8);
    trust(alice, carol, 2);
    trust(bob, carol, 5);
    trust(carol, dave, 9);
    trust(dave, alice, 7);

    print(weight_of(alice, bob));
    print(weight_of(alice, dave));
    print(trusted_by(carol, 1));
    print(spread(alice, 5, 2));
    print(distrust_weak(carol, 5));
}

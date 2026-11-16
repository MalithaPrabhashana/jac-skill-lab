node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

def trust(a: Person, b: Person, weight: int) -> None {
    targets = [a ->:Trusts:->];
    edges = [edge a ->:Trusts:->];
    for i in range(len(targets)) {
        if targets[i] == b {
            edges[i].weight = weight;
            return;
        }
    }
    a +>:Trusts(weight=weight):+> b;
}

def weight_of(a: Person, b: Person) -> int {
    targets = [a ->:Trusts:->];
    edges = [edge a ->:Trusts:->];
    for i in range(len(targets)) {
        if targets[i] == b {
            return edges[i].weight;
        }
    }
    return 0;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    names = [n.name for n in [p <-:Trusts:weight >= min_weight:<-]];
    return sorted(names);
}

walker Spread {
    has min_weight: int;
    has max_hops: int;
    has dist: dict[Person, int] = {};

    can step with Person entry {
        d = self.dist[here];
        if d >= self.max_hops {
            skip;
        }
        nxt = [here ->:Trusts:weight >= self.min_weight:->];
        for n in nxt {
            if n not in self.dist {
                self.dist[n] = d + 1;
                visit n;
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Spread(min_weight=min_weight, max_hops=max_hops);
    w.dist[start] = 0;
    start spawn w;
    names = [p.name for p in w.dist if p != start];
    return sorted(names);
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
    trust(bob, carol, 9);
    trust(carol, dave, 7);
    trust(dave, alice, 5);

    trust(alice, bob, 9);

    print(weight_of(alice, bob));
    print(weight_of(alice, carol));
    print(trusted_by(carol, 5));
    print(spread(alice, 5, 2));
    print(distrust_weak(carol, 5));
}

node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int = 1;
}

def trust(a: Person, b: Person, weight: int) -> None {
    targets: list[Person] = [a ->:Trusts:->];
    if b in targets {
        edges = [edge a ->:Trusts:->];
        idx = targets.index(b);
        edges[idx].weight = weight;
    } else {
        a +>:Trusts(weight=weight):+> b;
    }
}

def weight_of(a: Person, b: Person) -> int {
    targets: list[Person] = [a ->:Trusts:->];
    if b not in targets {
        return 0;
    }
    edges = [edge a ->:Trusts:->];
    idx = targets.index(b);
    return edges[idx].weight;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    return sorted([q.name for q in [p <-:Trusts:weight >= min_weight:<-]]);
}

walker Spread {
    has min_weight: int;
    has max_hops: int;
    has heard: dict[Person, int] = {};

    can step with Person entry {
        hop = self.heard[here];
        if hop >= self.max_hops {
            skip;
        }
        for nxt in [here ->:Trusts:weight >= self.min_weight:->] {
            if nxt not in self.heard or self.heard[nxt] > hop + 1 {
                self.heard[nxt] = hop + 1;
                visit nxt;
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Spread(min_weight=min_weight, max_hops=max_hops);
    w.heard[start] = 0;
    start spawn w;
    names: list[str] = [];
    for p in w.heard {
        if p != start {
            names.append(p.name);
        }
    }
    return sorted(names);
}

def distrust_weak(p: Person, below: int) -> int {
    n = len([edge p <-:Trusts:weight < below:<-]);
    del [edge p <-:Trusts:weight < below:<-];
    return n;
}

with entry:__main__ {
    alice = Person(name="alice");
    bob = Person(name="bob");
    carol = Person(name="carol");
    dave = Person(name="dave");

    trust(alice, bob, 8);
    trust(bob, carol, 5);
    trust(carol, alice, 2);
    trust(alice, dave, 1);
    trust(alice, bob, 9);

    print(weight_of(alice, bob));
    print(weight_of(bob, alice));
    print(trusted_by(bob, 1));
    print(spread(alice, 3, 2));
    print(distrust_weak(alice, 5));
    print(weight_of(dave, alice));
}

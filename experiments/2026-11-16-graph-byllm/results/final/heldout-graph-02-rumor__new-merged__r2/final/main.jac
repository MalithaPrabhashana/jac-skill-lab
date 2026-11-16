node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int = 1;
}

def trust(a: Person, b: Person, weight: int) -> None {
    targets = [a ->:Trusts:->];
    edges = [edge a ->:Trusts:->];
    i = 0;
    for t in targets {
        if t == b {
            edges[i].weight = weight;
            return;
        }
        i += 1;
    }
    a +>:Trusts(weight=weight):+> b;
}

def weight_of(a: Person, b: Person) -> int {
    targets = [a ->:Trusts:->];
    edges = [edge a ->:Trusts:->];
    i = 0;
    for t in targets {
        if t == b {
            return edges[i].weight;
        }
        i += 1;
    }
    return 0;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    names = [n.name for n in [p <-:Trusts:weight >= min_weight:<-]];
    return sorted(names);
}

walker Rumor {
    has min_weight: int;
    has max_hops: int;
    has heard: dict[Person, int] = {};

    can step with Person entry {
        hop = self.heard[here];
        if hop >= self.max_hops {
            skip;
        }
        for nb in [here ->:Trusts:weight >= self.min_weight:->] {
            if (nb not in self.heard) or (self.heard[nb] > hop + 1) {
                self.heard[nb] = hop + 1;
                visit nb;
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Rumor(min_weight=min_weight, max_hops=max_hops, heard={start: 0});
    start spawn w;
    return sorted([p.name for p in w.heard if p != start]);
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
    trust(bob, carol, 5);
    trust(carol, alice, 2);
    trust(alice, dave, 1);
    trust(bob, alice, 9);

    print(weight_of(alice, bob));
    trust(alice, bob, 3);
    print(weight_of(alice, bob));

    print(trusted_by(alice, 1));
    print(spread(alice, 3, 2));
    print(distrust_weak(alice, 3));
    print(weight_of(carol, alice));
}

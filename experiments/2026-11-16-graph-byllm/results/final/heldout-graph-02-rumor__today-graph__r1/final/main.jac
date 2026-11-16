node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

def trust(a: Person, b: Person, weight: int) -> None {
    targets = [a ->:Trusts:->];
    if b in targets {
        edges = [edge a ->:Trusts:->];
        idx = targets.index(b);
        edges[idx].weight = weight;
    } else {
        a +>:Trusts(weight=weight):+> b;
    }
}

def weight_of(a: Person, b: Person) -> int {
    targets = [a ->:Trusts:->];
    if b in targets {
        edges = [edge a ->:Trusts:->];
        idx = targets.index(b);
        return edges[idx].weight;
    }
    return 0;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    sources = [p <-:Trusts:weight >= min_weight:<-];
    return sorted([s.name for s in sources]);
}

def distrust_weak(p: Person, below: int) -> int {
    weak_edges = [edge p <-:Trusts:weight < below:<-];
    count = len(weak_edges);
    del [edge p <-:Trusts:weight < below:<-];
    return count;
}

walker Spread {
    has min_weight: int = 0;
    has max_hops: int = 0;
    has hop_of: dict[str, int] = {};
    has heard: list[str] = [];

    can on_person with Person entry {
        hop = self.hop_of[here.name] if here.name in self.hop_of else 0;
        if hop >= self.max_hops {
            return;
        }
        neighbors = [here ->:Trusts:weight >= self.min_weight:->];
        to_visit = [];
        for n in neighbors {
            new_hop = hop + 1;
            if (n.name not in self.hop_of) or (new_hop < self.hop_of[n.name]) {
                self.hop_of[n.name] = new_hop;
                self.heard.append(n.name);
                to_visit.append(n);
            }
        }
        visit to_visit;
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Spread(min_weight=min_weight, max_hops=max_hops);
    start spawn w;
    names = set(w.heard);
    names.discard(start.name);
    return sorted(names);
}

with entry:__main__ {
    alice = Person(name="alice");
    bob = Person(name="bob");
    carol = Person(name="carol");
    dave = Person(name="dave");

    root ++> alice;
    root ++> bob;
    root ++> carol;
    root ++> dave;

    trust(alice, bob, 8);
    trust(bob, carol, 6);
    trust(carol, alice, 9);   # trust can go in circles
    trust(bob, dave, 2);      # weak link

    print(f"weight alice->bob: {weight_of(alice, bob)}");
    print(f"weight bob->alice (none recorded): {weight_of(bob, alice)}");

    trust(alice, bob, 3);     # re-trusting updates the existing edge, not a new one
    print(f"weight alice->bob after update: {weight_of(alice, bob)}");

    print(f"trusted_by bob (>=5): {trusted_by(bob, 5)}");
    print(f"spread from alice (min 5, 2 hops): {spread(alice, 5, 2)}");

    removed = distrust_weak(bob, 5);
    print(f"removed weak edges into bob: {removed}");
    print(f"trusted_by bob (>=5) after cleanup: {trusted_by(bob, 5)}");
}

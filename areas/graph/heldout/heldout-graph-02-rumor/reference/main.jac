node Person {
    has name: str;
}

edge Trusts: Person --> Person {
    has weight: int;
}

walker Rumour {
    has min_weight: int;
    has max_hops: int;
    has hops: dict[Person, int] = {};

    can pass_on with Person entry {
        if len(self.hops) == 0 {
            self.hops[here] = 0;
        }
        d = self.hops[here];
        if d >= self.max_hops {
            return;
        }
        for nxt in [here ->:Trusts:weight >= self.min_weight:->] {
            if nxt not in self.hops {
                self.hops[nxt] = d + 1;
                visit nxt;
            }
        }
    }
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
    return existing[0].weight if existing else 0;
}

def trusted_by(p: Person, min_weight: int) -> list[str] {
    return sorted([s.name for s in [p <-:Trusts:weight >= min_weight:<-]]);
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = Rumour(min_weight=min_weight, max_hops=max_hops);
    start spawn w;
    return sorted([p.name for p in w.hops if p != start]);
}

def distrust_weak(p: Person, below: int) -> int {
    n = len([p <-:Trusts:weight < below:<-]);
    del [edge p <-:Trusts:weight < below:<-];
    return n;
}

with entry:__main__ {
    a = Person(name="Ana");
    b = Person(name="Bo");
    trust(a, b, 7);
    print(spread(a, 5, 2), trusted_by(b, 1));
}

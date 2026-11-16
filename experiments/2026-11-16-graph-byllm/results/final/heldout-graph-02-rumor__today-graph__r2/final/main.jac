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
    names = [n.name for n in [p <-:Trusts:weight >= min_weight:<-]];
    return sorted(names);
}

walker RumourSpread {
    has min_weight: int = 0;
    has max_hops: int = 0;
    has hop_of: dict[str, int] = {};
    has heard: list[str] = [];

    can traverse with Person entry {
        key = jid(here);
        if key not in self.hop_of {
            self.hop_of[key] = 0;
        } else {
            self.heard.append(here.name);
        }
        hop = self.hop_of[key];
        if hop >= self.max_hops {
            return;
        }
        next_people = [here ->:Trusts:weight >= self.min_weight:->];
        for n in next_people {
            nkey = jid(n);
            if nkey not in self.hop_of {
                self.hop_of[nkey] = hop + 1;
                visit n;
            }
        }
    }
}

def spread(start: Person, min_weight: int, max_hops: int) -> list[str] {
    w = start spawn RumourSpread(min_weight=min_weight, max_hops=max_hops);
    return sorted(w.heard);
}

def distrust_weak(p: Person, below: int) -> int {
    weak = [edge p <-:Trusts:weight < below:<-];
    count = len(weak);
    del [edge p <-:Trusts:weight < below:<-];
    return count;
}

with entry:__main__ {
    alice = Person(name="Alice");
    bob = Person(name="Bob");
    carol = Person(name="Carol");
    dave = Person(name="Dave");
    root ++> alice;
    root ++> bob;
    root ++> carol;
    root ++> dave;

    trust(alice, bob, 8);
    trust(bob, carol, 6);
    trust(carol, alice, 2);
    trust(alice, dave, 1);

    print("Alice trusts Bob with weight", weight_of(alice, bob));
    trust(alice, bob, 9);
    print("Updated weight:", weight_of(alice, bob));

    print("Who trusts Bob with weight >= 5?", trusted_by(bob, 5));
    print("Rumour from Alice (min_weight=5, max_hops=2):", spread(alice, 5, 2));

    removed = distrust_weak(alice, 5);
    print("Removed", removed, "weak trust edges pointing at Alice");
}

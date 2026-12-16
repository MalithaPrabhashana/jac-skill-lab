import from jaclang.comptime { reads }

obj Fit {
    has name: str;
    has good: list[str] = [];
}

node Bed {
    has name: str;
}

edge Holds: Bed --> Bed {}

"""Field of an object the call made."""
@reads
def fit_a(n: str) -> Fit {
    f = Fit(name=n);
    f.good.append("x");
    return f;
}

"""Local list passed to the constructor."""
@reads
def fit_b(n: str) -> Fit {
    good: list[str] = [];
    good.append("x");
    return Fit(name=n, good=good);
}

"""Edge reference from a node it is given."""
@reads
def beds_of(b: Bed) -> list[str] {
    return [x.name for x in [b ->:Holds:->]];
}

"""Appends to a list another function returned."""
def make -> list[str] {
    return [];
}

@reads
def fit_c -> list[str] {
    out = make();
    out.append("y");
    return out;
}

with entry {
    print(fit_a("a").good, fit_b("b").good, fit_c());
}

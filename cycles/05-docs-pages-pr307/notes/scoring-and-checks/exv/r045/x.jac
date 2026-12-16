import from jaclang.comptime { reads }

obj Fit {
    has good: list[str] = [];
}

@reads
def group(words: list[str]) -> dict[str, list[str]] {
    d: dict[str, list[str]] = {};
    for w in words {
        d[w[0]] = d.get(w[0], []) + [w];
    }
    return d;
}

@reads
def fit(words: list[str]) -> Fit {
    good: list[str] = [];
    good.append(words[0]);
    return Fit(good=good);
}

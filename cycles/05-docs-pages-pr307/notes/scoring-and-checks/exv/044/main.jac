# expect: E1643 x2
import from jaclang.comptime { reads }

obj Fit {
    has good: list[str] = [];
}

@reads
def group(words: list[str]) -> dict[str, list[str]] {
    d: dict[str, list[str]] = {};
    for w in words {
        d.setdefault(w[0], []).append(w);
    }
    return d;
}

@reads
def fit(words: list[str]) -> Fit {
    f = Fit();
    f.good.append(words[0]);
    return f;
}

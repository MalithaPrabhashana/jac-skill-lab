glob counts: dict[str, int] = {};
glob added: int = 0;

glob SAMPLE: str = """The cat sat on the mat.
The dog sat on the log!
A cat, a dog; the end?""";

def add_words(text: str) -> int {
    n = 0;
    for raw in text.split() {
        w = raw.lower().strip(".,!?;:");
        if not w {
            continue;
        }
        counts[w] = counts.get(w, 0) + 1;
        n += 1;
    }
    added += n;
    return n;
}

def count_of(word: str) -> int {
    return counts.get(word.lower(), 0);
}

def total -> int {
    return added;
}

def distinct -> int {
    return len(counts);
}

def top(n: int) -> list[str] {
    ranked = sorted(counts.keys(), key=lambda (w: str) { (-counts[w], w); });
    return ranked[:n];
}

def reset {
    counts.clear();
    added = 0;
}

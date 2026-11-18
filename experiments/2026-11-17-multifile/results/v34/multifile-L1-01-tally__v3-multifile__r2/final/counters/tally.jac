glob counts: dict[str, int] = {};
glob total_count: int = 0;

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away quickly!
Quick foxes and lazy dogs; who wins this time?""";

def add_words(text: str) -> int {
    words = text.split();
    added = 0;
    for w in words {
        lw = w.lower().strip(".,!?;:");
        if lw == "" {
            continue;
        }
        counts[lw] = counts.get(lw, 0) + 1;
        total_count += 1;
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    return counts.get(word.lower(), 0);
}

def total() -> int {
    return total_count;
}

def distinct() -> int {
    return len(counts);
}

def top(n: int) -> list[str] {
    words = list(counts.keys());
    ranked = sorted(words, key=lambda (w: str) { (-counts[w], w); });
    return ranked[:n];
}

def reset() {
    counts.clear();
    total_count = 0;
}

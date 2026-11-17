glob counts: dict[str, int] = {};

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away quickly!
Quick thinking foxes often outsmart lazy dogs, and the fox laughs.""";

def add_words(text: str) -> int {
    added = 0;
    for raw in text.split() {
        word = raw.lower().strip(".,!?;:");
        if word == "" {
            continue;
        }
        if word not in counts {
            counts[word] = 0;
        }
        counts[word] += 1;
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    return counts.get(word.lower(), 0);
}

def total() -> int {
    return sum(counts.values());
}

def distinct() -> int {
    return len(counts);
}

def top(n: int) -> list[str] {
    words = list(counts.keys());
    words = sorted(words, key=lambda (w: str) { (-counts[w], w); });
    return words[:n];
}

def reset {
    counts.clear();
}

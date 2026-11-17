glob tally: dict[str, int] = {};

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox is already gone.
Quick foxes and lazy dogs rarely meet twice!""";

def add_words(text: str) -> int {
    added = 0;
    for raw in text.split() {
        word = raw.lower().strip(".,!?;:");
        if word == "" {
            continue;
        }
        if word in tally {
            tally[word] = tally[word] + 1;
        } else {
            tally[word] = 1;
        }
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    key = word.lower();
    if key in tally {
        return tally[key];
    }
    return 0;
}

def total() -> int {
    sum: int = 0;
    for v in tally.values() {
        sum += v;
    }
    return sum;
}

def distinct() -> int {
    return len(tally);
}

def top(n: int) -> list[str] {
    words = list(tally.keys());
    ranked = sorted(words, key=lambda (w: str) { (-tally[w], w); });
    return ranked[:n];
}

def reset() {
    tally.clear();
}

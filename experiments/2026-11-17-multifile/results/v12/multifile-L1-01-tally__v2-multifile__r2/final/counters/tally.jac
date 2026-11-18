glob counts: dict[str, int] = {};

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away quickly!
Quick thinking, quick feet; the fox wins again.""";

def add_words(text: str) -> int {
    strip_chars = ".,!?;:";
    added = 0;
    for raw in text.split() {
        word = raw.lower().strip(strip_chars);
        if word == "" {
            continue;
        }
        counts[word] = counts.get(word, 0) + 1;
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    return counts.get(word.lower(), 0);
}

def total() -> int {
    sum = 0;
    for v in counts.values() {
        sum += v;
    }
    return sum;
}

def distinct() -> int {
    return len(counts);
}

def top(n: int) -> list[str] {
    pairs = [(-counts[w], w) for w in counts.keys()];
    pairs.sort();
    return [p[1] for p in pairs[:n]];
}

def reset() {
    counts.clear();
}

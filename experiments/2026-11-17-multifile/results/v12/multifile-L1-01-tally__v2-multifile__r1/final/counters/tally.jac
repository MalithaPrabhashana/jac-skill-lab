glob counts: dict[str, int] = {};
glob word_total: int = 0;

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away quickly!
Quick thinking, quick feet: the fox escapes the dog.""";

def add_words(text: str) -> int {
    added = 0;
    for raw in text.split() {
        word = raw.lower().strip(".,!?;:");
        if not word {
            continue;
        }
        counts[word] = counts.get(word, 0) + 1;
        word_total += 1;
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    return counts.get(word.lower(), 0);
}

def total() -> int {
    return word_total;
}

def distinct() -> int {
    return len(counts);
}

def top(n: int) -> list[str] {
    ordered = sorted(counts.keys(), key=lambda (w: str) { return (-counts[w], w); });
    return ordered[:n];
}

def reset {
    counts.clear();
    word_total = 0;
}

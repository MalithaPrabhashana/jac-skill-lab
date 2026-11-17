glob tally: dict[str, int] = {};

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away!
Quick thinking saved the fox; the lazy dog slept on.""";

def add_words(text: str) -> int {
    added: int = 0;
    for raw in text.split() {
        word: str = raw.lower().strip(".,!?;:");
        if word == "" {
            continue;
        }
        tally[word] = tally.get(word, 0) + 1;
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    return tally.get(word.lower(), 0);
}

def total() -> int {
    grand: int = 0;
    for count in tally.values() {
        grand += count;
    }
    return grand;
}

def distinct() -> int {
    return len(tally);
}

def top(n: int) -> list[str] {
    words: list[str] = list(tally.keys());
    words.sort();
    words.sort(key=lambda (w: str) -> int { -tally[w]; });
    return words[:n];
}

def reset() {
    tally.clear();
}

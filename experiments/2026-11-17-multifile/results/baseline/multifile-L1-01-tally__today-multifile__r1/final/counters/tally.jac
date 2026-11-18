glob tally: dict[str, int] = {};

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away!
Quick foxes and lazy dogs rarely meet; when they do, it is quite the sight.""";

def add_words(text: str) -> int {
    added: int = 0;
    for raw in text.split() {
        word = raw.lower().strip(".,!?;:");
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
    result: int = 0;
    for count in tally.values() {
        result += count;
    }
    return result;
}

def distinct() -> int {
    return len(tally);
}

def top(n: int) -> list[str] {
    words: list[str] = list(tally.keys());
    words.sort(key=lambda (w: str) -> tuple[int, str] { return (-tally[w], w); });
    return words[:n];
}

def reset {
    tally.clear();
}

"""Word tally shared across modules that import this file."""

glob SAMPLE: str = "The quick brown fox jumps over the lazy dog.\nThe dog barks, but the fox runs away!\nQuick thinking saved the fox; the dog gave up.\n";

glob tally: dict[str, int] = {};

def add_words(text: str) -> int {
    strip_chars = ".,!?;:";
    added = 0;
    for raw in text.split() {
        word = raw.lower().strip(strip_chars);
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

def total -> int {
    return sum(tally.values());
}

def distinct -> int {
    return len(tally);
}

def top(n: int) -> list[str] {
    ordered = sorted(tally.items(), key=lambda (item) { (-item[1], item[0]) });
    return [pair[0] for pair in ordered[:n]];
}

def reset {
    tally.clear();
}

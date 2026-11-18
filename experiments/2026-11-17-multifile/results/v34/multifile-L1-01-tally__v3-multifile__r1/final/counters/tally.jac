"""Word tally state shared by every module that imports this one."""

glob _counts: dict[str, int] = {};
glob _total: int = 0;

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away!
Quick thinking saved the fox; the dog gave up the chase.""";

def add_words(text: str) -> int {
    added: int = 0;
    for raw in text.split() {
        word = raw.lower().strip(".,!?;:");
        if word == "" {
            continue;
        }
        if word in _counts {
            _counts[word] += 1;
        } else {
            _counts[word] = 1;
        }
        _total += 1;
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    key = word.lower();
    if key in _counts {
        return _counts[key];
    }
    return 0;
}

def total() -> int {
    return _total;
}

def distinct() -> int {
    return len(_counts);
}

def top(n: int) -> list[str] {
    words = list(_counts.keys());
    words.sort();
    words.sort(key=lambda (w: str) -> int { -_counts[w]; });
    return words[:n];
}

def reset {
    _counts.clear();
    _total = 0;
}

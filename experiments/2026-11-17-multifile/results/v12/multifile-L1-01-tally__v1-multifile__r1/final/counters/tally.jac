glob counts: dict[str, int] = {};

glob SAMPLE: str = """The quick brown fox jumps over the lazy dog.
The dog barks, but the fox runs away quickly.
Quick thinking foxes and lazy dogs rarely meet twice.""";

def add_words(text: str) -> int {
    words = text.split();
    added = 0;
    for word in words {
        cleaned = word.lower().strip(".,!?;:");
        if cleaned == "" {
            continue;
        }
        if cleaned in counts {
            counts[cleaned] += 1;
        } else {
            counts[cleaned] = 1;
        }
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    key = word.lower();
    if key in counts {
        return counts[key];
    }
    return 0;
}

def total() -> int {
    sum = 0;
    for key in counts {
        sum += counts[key];
    }
    return sum;
}

def distinct() -> int {
    return len(counts);
}

def top(n: int) -> list[str] {
    words = list(counts.keys());
    ordered = sorted(words, key=lambda (w: str) { (-counts[w], w); });
    return ordered[:n];
}

def reset {
    counts.clear();
}

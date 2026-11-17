"""Word tally shared across modules."""

glob word_counts: dict[str, int] = {};

glob SAMPLE: str = "The quick brown fox jumps over the lazy dog.\nThe dog barks, but the fox runs away quickly.\nQuick thinking saved the day; the fox and the dog became friends.\n";

def add_words(text: str) -> int {
    added: int = 0;
    for raw_word in text.split() {
        word: str = raw_word.lower().strip(".,!?;:");
        if word == "" {
            continue;
        }
        if word in word_counts {
            word_counts[word] += 1;
        } else {
            word_counts[word] = 1;
        }
        added += 1;
    }
    return added;
}

def count_of(word: str) -> int {
    key: str = word.lower();
    if key in word_counts {
        return word_counts[key];
    }
    return 0;
}

def total() -> int {
    count: int = 0;
    for key in word_counts {
        count += word_counts[key];
    }
    return count;
}

def distinct() -> int {
    return len(word_counts);
}

def top(n: int) -> list[str] {
    pairs: list[tuple[str, int]] = [];
    for key in word_counts {
        pairs.append((key, word_counts[key]));
    }
    pairs.sort(key=lambda (pair: tuple[str, int]) { return (-pair[1], pair[0]); });
    result: list[str] = [];
    for pair in pairs[:n] {
        result.append(pair[0]);
    }
    return result;
}

def reset() {
    word_counts.clear();
}

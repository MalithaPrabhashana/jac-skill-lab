"""Word-counting helpers: full word-count dictionaries and top-N lookups."""

def word_counts(text: str) -> dict[str, int] {
    counts: dict[str, int] = {};
    for word in text.split() {
        counts[word] = counts.get(word, 0) + 1;
    }
    return counts;
}

def top_n_words(counts: dict[str, int], n: int) -> list[tuple[str, int]] {
    ranked = sorted(counts.items(), key=lambda (item: tuple[str, int]) { (-item[1], item[0]); });
    return ranked[:n];
}

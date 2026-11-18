"""Demo: clean a paragraph with textkit and print its top five words."""

import from textkit { to_lower, strip_punctuation, collapse_spaces, word_counts, top_n_words }

glob PARAGRAPH = """
Jac is a language for building AI-native software. Jac makes it easy to
write software, and software written in Jac can scale from a small script
to a large, distributed application. Jac, Jac, Jac -- software that grows
with you.
""";

with entry:__main__ {
    cleaned = collapse_spaces(strip_punctuation(to_lower(PARAGRAPH)));
    counts = word_counts(cleaned);
    top_five = top_n_words(counts, 5);
    print(f"Cleaned text: {cleaned}");
    print("Top 5 words:");
    for (word, count) in top_five {
        print(f"  {word}: {count}");
    }
}

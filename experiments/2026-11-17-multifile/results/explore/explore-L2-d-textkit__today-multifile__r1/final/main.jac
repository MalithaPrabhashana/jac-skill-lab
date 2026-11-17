import from textkit { clean_text, word_counts, top_n_words }

with entry:__main__ {
    paragraph = ("The quick brown fox jumps over the lazy dog. "
        + "The dog barks, and the fox runs away. The quick fox is quick!");

    cleaned = clean_text(paragraph);
    counts = word_counts(cleaned);
    top_five = top_n_words(counts, 5);

    print("Top 5 words:");
    for (word, count) in top_five {
        print(f"{word}: {count}");
    }
}

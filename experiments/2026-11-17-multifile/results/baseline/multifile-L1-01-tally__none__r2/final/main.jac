import from counters.tally { add_words, total, top, SAMPLE }

with entry:__main__ {
    add_words(SAMPLE);
    print(f"Total words: {total()}");
    print(f"Top 3: {top(3)}");
}

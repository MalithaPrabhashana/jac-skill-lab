import from counters.tally { add_words, total, top, SAMPLE }

with entry:__main__ {
    add_words(SAMPLE);
    print(f"total words: {total()}");
    print(f"top 3: {top(3)}");
}

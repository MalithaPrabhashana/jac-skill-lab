import from counters.tally { SAMPLE, add_words, total, top }

with entry:__main__ {
    add_words(SAMPLE);
    print(f"total words: {total()}");
    print(f"top three: {top(3)}");
}

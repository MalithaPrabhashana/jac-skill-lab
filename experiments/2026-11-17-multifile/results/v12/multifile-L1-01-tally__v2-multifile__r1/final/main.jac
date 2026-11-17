import from counters.tally { SAMPLE, add_words, total, top }

with entry:__main__ {
    add_words(SAMPLE);
    print(total());
    print(top(3));
}

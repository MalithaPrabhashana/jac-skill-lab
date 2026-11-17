import from counters.tally { add_words, total, top, SAMPLE }

with entry:__main__ {
    add_words(SAMPLE);
    print(total());
    print(top(3));
}

import from counters.tally { add_words, total, top, SAMPLE }

with entry:__main__ {
    add_words(SAMPLE);
    print("Total words:", total());
    print("Top 3 words:", top(3));
}

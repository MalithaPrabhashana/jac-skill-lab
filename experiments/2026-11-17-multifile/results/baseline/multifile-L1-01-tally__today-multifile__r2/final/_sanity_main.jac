import from counters.tally { add_words, count_of, total, distinct, top, reset }

with entry:__main__ {
    n: int = add_words("Hi! hi HI. ,,, bye-bye? bye: a a a b b c");
    print(n);
    print(count_of("HI"));
    print(total());
    print(distinct());
    print(top(5));
    reset();
    print(total(), distinct());
}

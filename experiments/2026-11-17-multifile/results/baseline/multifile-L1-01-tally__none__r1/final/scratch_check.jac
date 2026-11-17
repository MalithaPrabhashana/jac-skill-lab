import from counters.tally { add_words, count_of, total, distinct, top, reset }

with entry:__main__ {
    reset();
    n = add_words("Hi! Hi, world... World?! --- :: foo:bar");
    print(n);
    print(count_of("HI"));
    print(count_of("world"));
    print(total());
    print(distinct());
    print(top(5));
    reset();
    print(total());
    print(distinct());
}

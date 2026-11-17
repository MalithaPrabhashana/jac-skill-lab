import from counters.tally { add_words, count_of, total, distinct, top, reset }

with entry:__main__ {
    reset();
    n: int = add_words("Hi, hi! HI? ; the the the dog. dog cat");
    print(n);
    print(count_of("HI"));
    print(count_of("dog"));
    print(total());
    print(distinct());
    print(top(2));
    reset();
    print(total());
    print(distinct());
}

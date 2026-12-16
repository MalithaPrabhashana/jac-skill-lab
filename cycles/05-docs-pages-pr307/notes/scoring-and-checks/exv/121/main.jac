# expect: E2261
union Word {
    has whole: u32,
        half: u16 = 0;
}

with entry {
    print(Word().whole);
}

# expect: E2260 x2
union Word {
    has whole: u32,
        half: u16;
}

with entry {
    print(Word(whole=u32(1), half=u16(2)).whole, Word(u32(1)).whole);
}

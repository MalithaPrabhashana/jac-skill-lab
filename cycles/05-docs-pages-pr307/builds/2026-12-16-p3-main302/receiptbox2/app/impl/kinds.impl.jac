impl category_named(word: str) -> Category | None {
    for c in Category {
        if c.name.lower() == word.strip().lower() {
            return c;
        }
    }
    return None;
}

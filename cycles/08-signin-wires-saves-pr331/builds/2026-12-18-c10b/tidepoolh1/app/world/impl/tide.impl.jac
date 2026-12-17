impl level_of(n: int) -> Level {
    return LEVELS[n - 1];
}

impl last_level -> int {
    return len(LEVELS);
}

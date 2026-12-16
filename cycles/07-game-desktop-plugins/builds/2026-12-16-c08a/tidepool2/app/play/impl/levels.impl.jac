impl level_spec(n: int) -> Level {
    return LEVELS[min(max(n, 1), LAST_LEVEL) - 1];
}

impl Rng.unit -> float {
    self.state = (self.state * 1103515245 + 12345) % 2147483648;
    return self.state / 2147483648.0;
}

impl Rng.span(lo: float, hi: float) -> float {
    return lo + (hi - lo) * self.unit();
}

impl goal_size(level: int) -> float {
    return GOAL_SIZE[level - 1];
}

impl food_speed(level: int) -> float {
    return FOOD_SPEED[level - 1];
}

impl jelly_count(level: int) -> int {
    return JELLY_COUNT[level - 1];
}

impl jelly_speed(level: int) -> float {
    return JELLY_SPEED[level - 1];
}

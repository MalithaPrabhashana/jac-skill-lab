impl Rng.unit -> float {
    self.seed = (self.seed * 1103515245 + 12345) % 2147483648;
    return self.seed / 2147483648.0;
}

impl Rng.between(low: float, high: float) -> float {
    return low + (high - low) * self.unit();
}

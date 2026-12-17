"""A seeded random generator, so a game and its tests play the same every time."""

obj Rng {
    has seed: int = 20261218;

    def unit -> float;

    def between(low: float, high: float) -> float;
}

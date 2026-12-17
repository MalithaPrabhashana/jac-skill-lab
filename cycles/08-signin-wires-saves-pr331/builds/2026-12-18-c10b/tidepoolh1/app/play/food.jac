"""The food that falls through the pool: where each piece is and how fast it drops."""

glob FOOD_R: float = 8.0;

obj Food {
    has x: float,
        y: float,
        fall: float;

    def step(dt: float);
}

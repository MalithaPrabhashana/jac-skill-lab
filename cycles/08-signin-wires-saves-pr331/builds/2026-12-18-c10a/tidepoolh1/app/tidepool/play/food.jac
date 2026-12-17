"""A piece of food, falling through the water until the fish eats it or it sinks out of the pool."""

glob FOOD_RADIUS: float = 6.0;

obj Food {
    has x: float = 0.0,
        y: float = 0.0,
        speed: float = 90.0,
        radius: float = FOOD_RADIUS;

    def fall(dt: float);
}

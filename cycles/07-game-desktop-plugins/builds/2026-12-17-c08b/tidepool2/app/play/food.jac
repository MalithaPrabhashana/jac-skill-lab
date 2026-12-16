"""Food that drifts down from the surface, swaying as it sinks, until it is eaten or reaches the bottom."""

import from math { sin }

glob FOOD_RADIUS: float = 6.0,
     GROWTH: float = 1.5;

obj Food {
    has x: float,
        y: float,
        speed: float,
        sway: float = 0.0,
        age: float = 0.0,
        radius: float = FOOD_RADIUS;

    def drift(dt: float);
    def shown_x -> float;
    def is_gone -> bool;
    def touches(fish: Fish) -> bool;
}

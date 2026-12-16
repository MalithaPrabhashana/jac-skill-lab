"""What drifts through the pool besides the fish: food that sinks and sways, and jellyfish that cross in waves."""

import from math { sin, hypot }

obj Food {
    has x: float,
        y: float,
        speed: float,
        phase: float = 0.0,
        radius: float = 6.0,
        home: float = 0.0,
        age: float = 0.0;

    def postinit;
    def drift(dt: float);
    def touches(fish: Fish) -> bool;
}

obj Jelly {
    has x: float,
        line: float,
        heading: float,
        speed: float,
        swing: float = 50.0,
        pace: float = 1.6,
        phase: float = 0.0,
        radius: float = 18.0,
        y: float = 0.0,
        age: float = 0.0;

    def postinit;
    def drift(dt: float);
    def touches(fish: Fish) -> bool;
    def gone(width: float) -> bool;
}

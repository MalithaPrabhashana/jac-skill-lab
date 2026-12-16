"""What drifts in the pool besides the fish: food falling from the top, and a seeded source of chance."""

import from math { sin }

obj Chance {
    has seed: int = 1;

    def next -> float;
    def between(lo: float, hi: float) -> float;
}

obj Food {
    has x: float,
        y: float,
        fall: float,
        sway: float = 0.0,
        radius: float = 6.0;

    def drift(dt: float, clock: float);
}

obj Jelly {
    has x: float,
        base_y: float,
        vx: float,
        phase: float,
        swing: float = 40.0,
        beat: float = 1.6,
        y: float = 0.0,
        radius: float = 16.0;

    def drift(dt: float, clock: float);
    def gone -> bool;
}

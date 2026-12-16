"""What drifts in the pool beside the fish: food falling from the top, jellyfish crossing it, and how they move."""

import from math { sin }

obj Food {
    has x: float,
        y: float,
        speed: float,
        radius: float = 5.0,
        growth: float = 1.0,
        points: int = 10,
        phase: float = 0.0,
        age: float = 0.0;

    def fall(dt: float);
    def gone -> bool;
    def drawn_x -> float;
}

obj Jelly {
    has x: float,
        base_y: float,
        vx: float,
        radius: float = 18.0,
        amplitude: float = 40.0,
        wave: float = 1.5,
        phase: float = 0.0,
        age: float = 0.0;

    def swim(dt: float);
    def y -> float;
    def off_screen -> bool;
}

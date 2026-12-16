"""Jellyfish that drift side to side across the pool in a wavy line, and sting the fish they touch."""

import from math { sin }

glob JELLY_RADIUS: float = 22.0,
     OFFSTAGE: float = 70.0;

obj Jelly {
    has x: float,
        base_y: float,
        heading: float,
        speed: float,
        amp: float = 40.0,
        freq: float = 1.6,
        phase: float = 0.0,
        age: float = 0.0,
        radius: float = JELLY_RADIUS;

    def drift(dt: float);
    def y -> float;
    def is_past -> bool;
    def touches(fish: Fish) -> bool;
}

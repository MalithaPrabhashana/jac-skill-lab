"""The fish the player moves: where it is, how big it is, and how it swims in the pool."""

import from math { sqrt }

obj Fish {
    has x: float = 480.0,
        y: float = 320.0,
        size: float = 1.0,
        speed: float = 0.0,
        hx: float = 1.0,
        hy: float = 0.0;

    def radius -> float;

    def swim(left: bool, right: bool, up: bool, down: bool, dt: float);
}

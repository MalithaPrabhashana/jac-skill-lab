"""A jellyfish: it drifts across the pool in a wavy line, and touching it costs the fish a life."""

import from math { sin }

glob WAVE_HEIGHT: float = 36.0,
     WAVE_RATE: float = 2.0;

obj Jelly {
    has x: float = 0.0,
        y: float = 0.0,
        base_y: float = 0.0,
        phase: float = 0.0,
        speed: float = 40.0,
        radius: float = 16.0,
        clock: float = 0.0;

    def move(dt: float);
}

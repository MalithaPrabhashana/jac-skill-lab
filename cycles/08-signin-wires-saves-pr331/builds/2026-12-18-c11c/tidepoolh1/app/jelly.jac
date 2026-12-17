"""A jellyfish: it drifts across the pool in a wavy line, and comes back in at the far side when it leaves."""

import from math { sin }

glob JELLY_RADIUS: float = 16.0,
     WAVE_HEIGHT: float = 26.0,
     WAVE_RATE: float = 2.0,
     LANE_TOP: float = 130.0,
     LANE_BOTTOM: float = 510.0;

obj Jelly {
    has x: float,
        lane: float,
        phase: float,
        speed: float,
        y: float = 0.0,
        clock: float = 0.0,
        radius: float = JELLY_RADIUS;

    def advance(dt: float, rng: Rng);
}

def spawn_jelly(rng: Rng, speed: float) -> Jelly;

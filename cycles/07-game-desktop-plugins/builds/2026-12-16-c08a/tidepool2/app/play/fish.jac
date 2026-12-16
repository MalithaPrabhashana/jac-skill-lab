"""The player's fish: where it is, how it swims, which way it faces, how big it is, and its guard after a sting."""

import from math { exp }

glob START_RADIUS: float = 14.0,
     BASE_SPEED: float = 130.0,
     MAX_SPEED: float = 300.0,
     ACCEL: float = 320.0,
     DRAG: float = 6.0;

obj Fish {
    has x: float,
        y: float,
        vx: float = 0.0,
        vy: float = 0.0,
        radius: float = 14.0,
        facing: float = 1.0,
        guard: float = 0.0;

    def steer(dx: float, dy: float, dt: float);
    def keep_inside(left: float, top: float, right: float, bottom: float);
    def grow(amount: float);
    def can_be_hurt -> bool;
    def shown -> bool;
}

def swim_axis(v: float, dir: float, dt: float) -> float;

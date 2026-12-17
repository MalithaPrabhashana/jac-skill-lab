"""The fish: where it is, how fast it swims under the keys, and how big it has grown."""

import from math { sqrt }

glob ACCEL: float = 700.0,
     FRICTION: float = 3.0,
     TOP_SPEED: float = 260.0,
     START_SIZE: float = 14.0;

obj Fish {
    has x: float = 480.0,
        y: float = 320.0,
        vx: float = 0.0,
        vy: float = 0.0,
        size: float = START_SIZE;

    def step(dx: float, dy: float, dt: float);

    def reaches(x: float, y: float, radius: float) -> bool;
}

"""The fish and the keys that steer it: how it swims, how it grows, and where the walls of the pool stop it."""

obj Pad {
    has left: bool = False,
        right: bool = False,
        up: bool = False,
        down: bool = False;
}

obj Fish {
    has x: float = 480.0,
        y: float = 320.0,
        vx: float = 0.0,
        vy: float = 0.0,
        facing: float = 1.0,
        size: float = 18.0;

    def steer(pad: Pad, dt: float);

    def keep_inside;

    def reaches(x: float, y: float, radius: float) -> bool;

    def grow(amount: float);
}

def ramp(v: float, target: float, dt: float) -> float;

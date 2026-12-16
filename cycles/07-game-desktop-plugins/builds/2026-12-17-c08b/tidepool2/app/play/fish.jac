"""The player's fish: where it swims, how fast, how big it is, and how long it cannot be hurt."""

glob POOL_W: float = 960.0,
     POOL_H: float = 640.0,
     SURFACE: float = 48.0,
     START_RADIUS: float = 14.0,
     BASE_SPEED: float = 150.0,
     MAX_SPEED: float = 300.0,
     ACCEL: float = 420.0,
     DRAG: float = 520.0,
     GUARD_TIME: float = 2.0;

obj Pad {
    has up: bool = False,
        down: bool = False,
        left: bool = False,
        right: bool = False,
        start: bool = False,
        pause: bool = False,
        erase: bool = False,
        typed: str = "";
}

obj Fish {
    has x: float = POOL_W / 2.0,
        y: float = POOL_H / 2.0,
        vx: float = 0.0,
        vy: float = 0.0,
        radius: float = START_RADIUS,
        facing: float = 1.0,
        guard: float = 0.0;

    def steer(pad: Pad, dt: float);
    def hurt;
    def is_guarded -> bool;
    def is_shown -> bool;
}

def axis_speed(v: float, push: float, dt: float) -> float;

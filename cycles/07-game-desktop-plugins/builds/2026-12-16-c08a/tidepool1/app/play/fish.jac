"""The player's fish: the keys it is steered by, its speed, its size and the pool's walls."""

glob POOL_W: float = 960.0,
     POOL_H: float = 640.0,
     TOP: float = 48.0,
     ACCEL: float = 900.0,
     MAX_SPEED: float = 280.0,
     DRAG: float = 3.5,
     START_SIZE: float = 14.0;

obj Pad {
    has left: bool = False,
        right: bool = False,
        up: bool = False,
        down: bool = False,
        start: bool = False,
        pause: bool = False,
        erase: bool = False,
        typed: str = "";
}

obj Fish {
    has x: float = POOL_W / 2.0,
        y: float = (POOL_H + TOP) / 2.0,
        vx: float = 0.0,
        vy: float = 0.0,
        size: float = START_SIZE,
        facing: float = 1.0;

    def steer(pad: Pad, dt: float);
    def speed -> float;
    def touches(px: float, py: float, radius: float) -> bool;
}

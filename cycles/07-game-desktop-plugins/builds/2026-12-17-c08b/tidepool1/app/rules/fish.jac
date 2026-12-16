"""The player's fish and the keys of a frame: how the fish speeds up, slows down and stays in the pool."""

obj Pad {
    has left: bool = False,
        right: bool = False,
        up: bool = False,
        down: bool = False,
        start: bool = False,
        pause: bool = False,
        erase: bool = False,
        letters: str = "";
}

obj Fish {
    has x: float = 480.0,
        y: float = 320.0,
        vx: float = 0.0,
        vy: float = 0.0,
        size: float = 14.0,
        facing: float = 1.0;

    def steer(pad: Pad, dt: float);
    def top_speed -> float;
}

def eased(v: float, want: float, dt: float) -> float;

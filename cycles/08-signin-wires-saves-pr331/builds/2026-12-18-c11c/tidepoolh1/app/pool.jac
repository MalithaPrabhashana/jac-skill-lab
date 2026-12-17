"""The pool, its size, the five tides, and the seeded random source that makes what drifts into it."""

glob POOL_W: float = 960.0,
     POOL_H: float = 640.0,
     MAX_SPEED: float = 260.0,
     ACCEL: float = 520.0,
     DECEL: float = 380.0,
     DIAGONAL: float = 0.7071,
     TIDE_COUNT: int = 5,
     GOAL_SIZE: list[float] = [24.0, 30.0, 36.0, 42.0, 48.0],
     FOOD_SPEED: list[float] = [70.0, 90.0, 110.0, 130.0, 150.0],
     JELLY_COUNT: list[int] = [2, 3, 4, 5, 6],
     JELLY_SPEED: list[float] = [50.0, 70.0, 90.0, 110.0, 130.0];

obj Rng {
    has state: int = 20261218;

    def unit -> float;

    def span(lo: float, hi: float) -> float;
}

def goal_size(level: int) -> float;

def food_speed(level: int) -> float;

def jelly_count(level: int) -> int;

def jelly_speed(level: int) -> float;

"""The pool's size and the numbers each of the five levels is tuned by."""

glob POOL_W: float = 960.0,
     POOL_H: float = 640.0,
     FLOOR: float = 614.0,
     SURFACE: float = 48.0,
     LAST_LEVEL: int = 5,
     START_SIZE: float = 14.0,
     START_LIVES: int = 3,
     GUARD_TIME: float = 2.0;

obj Tune {
    has food_every: float,
        food_fall: float,
        jellies: int,
        jelly_speed: float,
        grow_to: float;
}

def tune_for(level: int) -> Tune;

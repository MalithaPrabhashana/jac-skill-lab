"""The game's state: the fish, food, jellyfish, lives, score and level, stepped in fixed steps by advance(pad, dt)."""

import from random { Random }

glob STEP: float = 1.0 / 120.0,
     LIVES: int = 3,
     SAFE_TIME: float = 2.0,
     TIDE_TIME: float = 2.5;

enum Phase {
    PLAYING,
    OVER,
    WON,
}

obj Level {
    has food_every: float,
        food_speed: float,
        jellies: int,
        jelly_speed: float,
        goal: float;
}

glob LEVELS: list[Level] = [
    Level(food_every=0.9, food_speed=60.0, jellies=2, jelly_speed=60.0, goal=30.0),
    Level(food_every=0.8, food_speed=80.0, jellies=3, jelly_speed=80.0, goal=32.0),
    Level(food_every=0.7, food_speed=100.0, jellies=4, jelly_speed=100.0, goal=34.0),
    Level(food_every=0.6, food_speed=125.0, jellies=5, jelly_speed=120.0, goal=36.0),
    Level(food_every=0.5, food_speed=150.0, jellies=6, jelly_speed=140.0, goal=38.0),
];

obj Game {
    has fish: Fish = Fish(),
        rng: Random = Random(),
        foods: list[Food] = [],
        jellies: list[Jelly] = [],
        phase: Phase = Phase.PLAYING,
        clock: float = 0.0,
        score: int = 0,
        level: int = 1,
        lives: int = LIVES,
        safe: float = 0.0,
        tide: float = 0.0,
        food_timer: float = 0.0;

    def postinit;
    def advance(pad: Pad, dt: float);
    def tick(pad: Pad, dt: float);
    def rules -> Level;
    def start_level(number: int);
    def new_jelly(slot: int) -> Jelly;
    def drop_food;
    def eat;
    def sting;
    def blinking -> bool;
}

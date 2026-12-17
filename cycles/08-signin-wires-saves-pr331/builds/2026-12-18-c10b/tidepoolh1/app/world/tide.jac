"""The levels of the tide: how far the fish must grow in each, how fast food falls, and the jellyfish and water."""

obj Level {
    has goal: float,
        food_every: float,
        food_fall: float,
        jellies: int,
        jelly_speed: float,
        water: list[int];
}

glob LEVELS: list[Level] = [
    Level(
        goal=2.4,
        food_every=1.0,
        food_fall=110.0,
        jellies=2,
        jelly_speed=60.0,
        water=[150, 215, 235],
    ),
    Level(
        goal=2.8,
        food_every=0.9,
        food_fall=130.0,
        jellies=3,
        jelly_speed=80.0,
        water=[130, 220, 205],
    ),
    Level(
        goal=3.2,
        food_every=0.8,
        food_fall=150.0,
        jellies=4,
        jelly_speed=100.0,
        water=[170, 225, 160],
    ),
    Level(
        goal=3.6,
        food_every=0.7,
        food_fall=170.0,
        jellies=5,
        jelly_speed=120.0,
        water=[190, 200, 235],
    ),
    Level(
        goal=4.0,
        food_every=0.6,
        food_fall=190.0,
        jellies=6,
        jelly_speed=140.0,
        water=[150, 175, 215],
    ),
];

def level_of(n: int) -> Level;

def last_level -> int;

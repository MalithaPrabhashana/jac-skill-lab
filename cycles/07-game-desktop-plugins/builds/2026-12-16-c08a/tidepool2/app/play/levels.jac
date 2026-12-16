"""The five levels: how fast food falls and how often, how many jellyfish swim and how fast, and the size that wins it."""

obj Level {
    has food_speed: float,
        food_every: float,
        jellies: int,
        jelly_speed: float;
}

glob LAST_LEVEL: int = 5,
     GOAL_RADIUS: float = 32.0,
     GROW: float = 1.5,
     LEVELS: list[Level] = [
         Level(food_speed=60.0, food_every=0.9, jellies=1, jelly_speed=60.0),
         Level(food_speed=80.0, food_every=0.8, jellies=2, jelly_speed=75.0),
         Level(food_speed=100.0, food_every=0.7, jellies=3, jelly_speed=90.0),
         Level(food_speed=125.0, food_every=0.6, jellies=4, jelly_speed=105.0),
         Level(food_speed=150.0, food_every=0.5, jellies=5, jelly_speed=120.0),
     ];

def level_spec(n: int) -> Level;

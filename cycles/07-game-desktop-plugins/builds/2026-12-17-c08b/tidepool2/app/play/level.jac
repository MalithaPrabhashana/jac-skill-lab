"""The five levels: how fast food falls, how many jellyfish swim, how big the fish must grow, the water's colour."""

obj Tint {
    has r: int,
        g: int,
        b: int;

    def blend(other: Tint, t: float) -> Tint;
}

obj Level {
    has number: int,
        goal_radius: float,
        food_every: float,
        food_speed: float,
        jellies: int,
        jelly_speed: float,
        water: Tint;
}

glob LEVELS: list[Level] = [
    Level(1, 29.0, 0.9, 70.0, 1, 70.0, Tint(40, 140, 170)),
    Level(2, 30.5, 0.8, 90.0, 2, 85.0, Tint(30, 110, 165)),
    Level(3, 32.0, 0.7, 110.0, 3, 100.0, Tint(55, 85, 155)),
    Level(4, 33.5, 0.62, 130.0, 4, 115.0, Tint(95, 70, 140)),
    Level(5, 35.0, 0.55, 150.0, 5, 130.0, Tint(25, 55, 95)),
];

def level_of(n: int) -> Level;

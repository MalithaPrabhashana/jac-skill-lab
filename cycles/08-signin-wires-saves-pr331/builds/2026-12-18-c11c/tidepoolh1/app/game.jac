"""The rules of Tidepool: food that drifts down, what the fish eats, the jellyfish that cost lives, the score."""

glob FOOD_RADIUS: float = 7.0,
     SPAWN_EVERY: float = 0.8,
     GROWTH_PER_FOOD: float = 1.0,
     POINTS_PER_FOOD: int = 10,
     LIVES: int = 3,
     HURT_SECONDS: float = 2.0,
     TIDE_SECONDS: float = 2.0;

obj Food {
    has x: float,
        y: float,
        alive: bool = True;

    def fall(speed: float, dt: float);
}

obj Game {
    has fish: Fish = Fish(),
        foods: list[Food] = [],
        jellies: list[Jelly] = [],
        rng: Rng = Rng(),
        score: int = 0,
        eaten: int = 0,
        level: int = 1,
        lives: int = LIVES,
        status: str = "playing",
        spawn_timer: float = 0.0,
        hurt_timer: float = 0.0,
        tide_timer: float = 0.0;

    def postinit;

    def advance(pad: Pad, dt: float);

    def drop_food;

    def eat_food;

    def touch_jellies;

    def check_tide;

    def start_tide;

    def fish_visible -> bool;
}

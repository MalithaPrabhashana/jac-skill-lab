"""The five tides: each level's food, jellyfish, water colour and the size the fish must reach."""

glob LAST_LEVEL: int = 5;

obj Tide {
    has level: int = 1,
        food_speed: float = 90.0,
        jelly_count: int = 2,
        jelly_speed: float = 40.0,
        goal: float = 24.0,
        water_r: int = 28,
        water_g: int = 110,
        water_b: int = 140;
}

def tide_for(level: int) -> Tide;

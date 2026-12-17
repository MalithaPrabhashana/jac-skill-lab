impl tide_for(level: int) -> Tide {
    return Tide(
        level=level,
        food_speed=90.0 + 25.0 * (level - 1),
        jelly_count=2 + level,
        jelly_speed=40.0 + 15.0 * (level - 1),
        goal=24.0 + 6.0 * (level - 1),
        water_r=28 + 12 * (level - 1),
        water_g=110 - 14 * (level - 1),
        water_b=140 + 8 * (level - 1),
    );
}

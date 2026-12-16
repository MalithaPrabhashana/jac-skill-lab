impl tune_for(level: int) -> Tune {
    step = max(0, min(level, LAST_LEVEL) - 1);
    return Tune(
        food_every=0.9 - 0.1 * step,
        food_fall=70.0 + 22.0 * step,
        jellies=2 + step,
        jelly_speed=70.0 + 16.0 * step,
        grow_to=30.0 + 2.0 * step,
    );
}

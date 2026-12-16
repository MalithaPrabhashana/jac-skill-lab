test "there are five levels" {
    assert LAST_LEVEL == 5 and len(LEVELS) == 5;
}

test "each level is harder than the one before" {
    for n in range(2, LAST_LEVEL + 1) {
        easier = level_spec(n - 1);
        harder = level_spec(n);
        assert harder.food_speed > easier.food_speed, f"food speed at {n}";
        assert harder.food_every < easier.food_every, f"food interval at {n}";
        assert harder.jellies > easier.jellies, f"jellies at {n}";
        assert harder.jelly_speed > easier.jelly_speed, f"jelly speed at {n}";
    }
}

test "a level out of range is the nearest real one" {
    assert level_spec(0) == level_spec(1);
    assert level_spec(9) == level_spec(LAST_LEVEL);
}

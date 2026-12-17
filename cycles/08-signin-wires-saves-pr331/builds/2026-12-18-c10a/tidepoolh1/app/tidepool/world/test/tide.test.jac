test "each tide is faster and busier than the last" {
    for level in range(1, LAST_LEVEL) {
        now = tide_for(level);
        next = tide_for(level + 1);
        assert next.food_speed > now.food_speed;
        assert next.jelly_count > now.jelly_count;
        assert next.jelly_speed > now.jelly_speed;
        assert next.goal > now.goal;
    }
}

test "each tide has a water colour of its own" {
    colours: set[tuple[int, int, int]] = set();
    for level in range(1, LAST_LEVEL + 1) {
        t = tide_for(level);
        colours.add((t.water_r, t.water_g, t.water_b));
    }
    assert len(colours) == LAST_LEVEL;
}

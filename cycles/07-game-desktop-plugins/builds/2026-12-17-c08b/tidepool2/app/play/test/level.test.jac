test "there are five levels, numbered in order" {
    assert len(LEVELS) == 5;
    assert [lv.number for lv in LEVELS] == [1, 2, 3, 4, 5];
}

test "each level is harder than the one before" {
    for i in range(1, len(LEVELS)) {
        (was, now) = (LEVELS[i - 1], LEVELS[i]);
        assert now.food_speed > was.food_speed;
        assert now.food_every < was.food_every;
        assert now.jellies > was.jellies;
        assert now.jelly_speed > was.jelly_speed;
        assert now.goal_radius >= was.goal_radius;
    }
}

test "each level has a water colour of its own" {
    colours = {(lv.water.r, lv.water.g, lv.water.b) for lv in LEVELS};
    assert len(colours) == len(LEVELS);
}

test "level_of clamps to the levels there are" {
    assert level_of(0).number == 1;
    assert level_of(3).number == 3;
    assert level_of(9).number == 5;
}

test "a tint blends from one colour to another" {
    a = Tint(0, 100, 200);
    b = Tint(100, 100, 0);
    assert a.blend(b, 0.0) == a;
    assert a.blend(b, 1.0) == b;
    assert a.blend(b, 0.5) == Tint(50, 100, 100);
    assert a.blend(b, 2.0) == b;
}

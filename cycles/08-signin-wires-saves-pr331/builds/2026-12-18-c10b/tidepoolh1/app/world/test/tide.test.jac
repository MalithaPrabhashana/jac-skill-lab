test "there are five levels and the last one is the last" {
    assert last_level() == 5;
    assert len(LEVELS) == 5;
}

test "each level asks more of the fish and the pool" {
    for n in range(1, 5) {
        assert level_of(n + 1).goal > level_of(n).goal;
        assert level_of(n + 1).jellies > level_of(n).jellies;
        assert level_of(n + 1).jelly_speed > level_of(n).jelly_speed;
        assert level_of(n + 1).food_fall > level_of(n).food_fall;
        assert level_of(n + 1).food_every < level_of(n).food_every;
    }
}

test "each level has its own colour of water" {
    assert level_of(1).water != level_of(2).water;
    assert len(level_of(3).water) == 3;
}

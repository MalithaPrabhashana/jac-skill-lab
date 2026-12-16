test "each level is harder than the one before" {
    for level in range(2, LAST_LEVEL + 1) {
        was = tune_for(level - 1);
        now = tune_for(level);
        assert now.food_every < was.food_every;
        assert now.food_fall > was.food_fall;
        assert now.jellies > was.jellies;
        assert now.jelly_speed > was.jelly_speed;
    }
}

test "there are five levels and the tune holds past them" {
    assert LAST_LEVEL == 5;
    assert tune_for(9) == tune_for(LAST_LEVEL);
    assert tune_for(0) == tune_for(1);
    assert tune_for(1).grow_to > START_SIZE;
}

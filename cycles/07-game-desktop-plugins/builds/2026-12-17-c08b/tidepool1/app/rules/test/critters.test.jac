test "chance is the same for the same seed and stays in its range" {
    a = Chance(seed=7);
    b = Chance(seed=7);
    for _ in range(200) {
        x = a.next();
        assert x == b.next();
        assert 0.0 <= x < 1.0;
        y = a.between(5.0, 9.0);
        b.next();
        assert 5.0 <= y < 9.0;
    }
}

test "food falls at its own speed and sways a little" {
    food = Food(x=100.0, y=0.0, fall=60.0);
    for _ in range(60) {
        food.drift(1.0 / 60.0, 0.5);
    }
    assert abs(food.y - 60.0) < 0.001;
    assert abs(food.x - 100.0) < 15.0;
}

test "a jellyfish crosses the pool on a wave" {
    jelly = Jelly(x=0.0, base_y=300.0, vx=100.0, phase=0.0, swing=40.0, beat=2.0);
    ys: list[float] = [];
    clock = 0.0;
    for _ in range(240) {
        clock += 1.0 / 60.0;
        jelly.drift(1.0 / 60.0, clock);
        ys.append(jelly.y);
        assert 260.0 - 0.001 <= jelly.y <= 340.0 + 0.001;
    }
    assert abs(jelly.x - 400.0) < 0.001;
    assert max(ys) > 330.0 and min(ys) < 270.0;
}

test "a jellyfish is gone once it has left by the far side" {
    right = Jelly(x=POOL_W + 41.0, base_y=300.0, vx=50.0, phase=0.0);
    left = Jelly(x=-41.0, base_y=300.0, vx=-50.0, phase=0.0);
    entering = Jelly(x=-30.0, base_y=300.0, vx=50.0, phase=0.0);
    assert right.gone() and left.gone();
    assert not entering.gone();
}

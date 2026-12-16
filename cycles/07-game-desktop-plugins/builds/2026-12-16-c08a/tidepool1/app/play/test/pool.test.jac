test "food falls at its speed and is gone below the pool" {
    food = Food(x=100.0, y=60.0, speed=120.0);
    food.fall(0.5);
    assert food.y == 120.0;
    assert not food.gone();
    food.y = POOL_H + food.radius + 1.0;
    assert food.gone();
}

test "food sways a little as it falls" {
    food = Food(x=100.0, y=60.0, speed=0.0);
    seen: list[float] = [];
    for _ in range(60) {
        food.fall(0.05);
        seen.append(food.drawn_x());
    }
    assert max(seen) - min(seen) > 4.0;
    assert all([abs(x - 100.0) <= 6.0 for x in seen]);
}

test "a jellyfish moves side to side in a wavy line" {
    j = Jelly(x=0.0, base_y=300.0, vx=100.0, amplitude=40.0, wave=2.0);
    heights: list[float] = [];
    for _ in range(200) {
        j.swim(0.02);
        heights.append(j.y());
    }
    assert abs(j.x - 400.0) < 0.001;
    assert max(heights) > 330.0 and min(heights) < 270.0;
}

test "a jellyfish is off screen only once past the far side" {
    right = Jelly(x=POOL_W + 100.0, base_y=200.0, vx=50.0);
    assert right.off_screen();
    entering = Jelly(x=-100.0, base_y=200.0, vx=50.0);
    assert not entering.off_screen();
    left = Jelly(x=-100.0, base_y=200.0, vx=-50.0);
    assert left.off_screen();
}

test "food sinks at its speed and sways near where it fell" {
    food = Food(x=300.0, y=50.0, speed=80.0);
    for _ in range(100) {
        food.drift(0.01);
        assert abs(food.x - 300.0) <= 10.0;
    }
    assert abs(food.y - 130.0) < 0.001;
}

test "food touches a fish it overlaps" {
    fish = Fish(x=200.0, y=200.0, radius=14.0);
    assert Food(x=210.0, y=205.0, speed=0.0).touches(fish);
    assert not Food(x=230.0, y=200.0, speed=0.0).touches(fish);
}

test "a jellyfish crosses the pool in a wavy line" {
    jelly = Jelly(x=-40.0, line=300.0, heading=1.0, speed=100.0, swing=50.0);
    ys = set[int]();
    for _ in range(300) {
        jelly.drift(0.01);
        assert 250.0 <= jelly.y <= 350.0;
        ys.add(int(jelly.y));
    }
    assert abs(jelly.x - 260.0) < 0.001, f"x {jelly.x}";
    assert len(ys) > 20, "it goes up and down";
}

test "a jellyfish is gone once past the far side" {
    right = Jelly(x=900.0, line=300.0, heading=1.0, speed=100.0);
    assert not right.gone(960.0);
    right.x = 1030.0;
    assert right.gone(960.0);
    left = Jelly(x=-70.0, line=300.0, heading=-1.0, speed=100.0);
    assert left.gone(960.0);
    left.x = -10.0;
    assert not left.gone(960.0);
}

test "a jellyfish touches a fish near its bell" {
    fish = Fish(x=500.0, y=300.0, radius=14.0);
    near = Jelly(x=520.0, line=300.0, heading=1.0, speed=0.0, swing=0.0);
    far = Jelly(x=600.0, line=300.0, heading=1.0, speed=0.0, swing=0.0);
    assert near.touches(fish);
    assert not far.touches(fish);
}

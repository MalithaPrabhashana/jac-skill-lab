test "the fish swims in the way its keys point" {
    f = Fish();
    f.swim(False, True, False, False, 0.1);
    assert f.x > 480.0;
    assert abs(f.y - 320.0) < 0.001;
}

test "a diagonal heading is one unit long" {
    f = Fish();
    f.swim(True, False, False, True, 0.1);
    assert abs(f.hx * f.hx + f.hy * f.hy - 1.0) < 0.0001;
    assert f.hx < 0.0;
    assert f.hy > 0.0;
}

test "holding a key speeds the fish up, a little at a time" {
    f = Fish();
    f.swim(False, True, False, False, 0.5);
    first = f.speed;
    f.swim(False, True, False, False, 0.5);
    assert f.speed > first;
    for i in range(100) {
        f.swim(False, True, False, False, 0.1);
    }
    assert f.speed <= 320.0;
    assert f.speed > 300.0;
}

test "letting go slows the fish down" {
    f = Fish();
    for i in range(10) {
        f.swim(False, True, False, False, 0.1);
    }
    fast = f.speed;
    f.swim(False, False, False, False, 0.5);
    assert f.speed < fast;
    assert f.speed >= 0.0;
}

test "the fish stays inside the pool" {
    f = Fish();
    f.x = 950.0;
    f.y = 630.0;
    f.swim(True, False, False, True, 0.0);
    assert f.x <= POOL_W - f.radius();
    assert f.y <= POOL_H - f.radius();
    f.swim(False, True, True, False, 60.0);
    assert f.x <= POOL_W - f.radius();
    assert f.y >= f.radius();
}

test "the fish is bigger as it grows" {
    f = Fish(size=2.0);
    assert abs(f.radius() - 32.0) < 0.001;
}

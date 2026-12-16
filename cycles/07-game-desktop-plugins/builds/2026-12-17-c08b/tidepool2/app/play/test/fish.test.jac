test "a still fish stays where it is" {
    f = Fish();
    f.steer(Pad(), 0.5);
    assert f.x == POOL_W / 2.0 and f.y == POOL_H / 2.0;
}

test "holding a key starts at the base speed and speeds up" {
    f = Fish();
    f.steer(Pad(right=True), 0.01);
    first = f.vx;
    assert first >= BASE_SPEED;
    for _ in range(50) {
        f.steer(Pad(right=True), 0.01);
    }
    assert f.vx > first;
    assert f.vx <= MAX_SPEED;
}

test "speed never passes the top speed, even on a diagonal" {
    f = Fish(x=100.0, y=100.0);
    for _ in range(300) {
        f.steer(Pad(right=True, down=True), 0.01);
        f.x = 100.0;
        f.y = 100.0;
    }
    assert (f.vx * f.vx + f.vy * f.vy) ** 0.5 <= MAX_SPEED + 0.001;
}

test "letting go slows the fish to a stop" {
    f = Fish();
    for _ in range(30) {
        f.steer(Pad(left=True), 0.01);
    }
    moving = abs(f.vx);
    f.steer(Pad(), 0.05);
    assert 0.0 < abs(f.vx) and abs(f.vx) < moving;
    for _ in range(100) {
        f.steer(Pad(), 0.01);
    }
    assert f.vx == 0.0;
}

test "turning round goes the other way at once" {
    f = Fish();
    for _ in range(30) {
        f.steer(Pad(right=True), 0.01);
    }
    f.steer(Pad(left=True), 0.01);
    assert f.vx < 0.0;
    assert f.facing == -1.0;
}

test "WASD and arrows move all four ways" {
    for (pad, dx, dy) in [
        (Pad(up=True), 0.0, -1.0),
        (Pad(down=True), 0.0, 1.0),
        (Pad(left=True), -1.0, 0.0),
        (Pad(right=True), 1.0, 0.0),
    ] {
        f = Fish();
        f.steer(pad, 0.1);
        assert (f.x - POOL_W / 2.0) * dx >= 0.0 and (f.y - POOL_H / 2.0) * dy >= 0.0;
        assert f.x != POOL_W / 2.0 or f.y != POOL_H / 2.0;
    }
}

test "the fish stays inside the pool and below the surface" {
    f = Fish();
    for _ in range(400) {
        f.steer(Pad(left=True, up=True), 0.02);
    }
    assert f.x == f.radius;
    assert f.y == SURFACE + f.radius;
    for _ in range(400) {
        f.steer(Pad(right=True, down=True), 0.02);
    }
    assert f.x == POOL_W - f.radius;
    assert f.y == POOL_H - f.radius;
}

test "a hurt fish is guarded for two seconds and blinks" {
    f = Fish();
    f.hurt();
    assert f.is_guarded();
    seen = set[bool]();
    for _ in range(19) {
        f.steer(Pad(), 0.1);
        seen.add(f.is_shown());
    }
    assert f.is_guarded();
    assert seen == {True, False};
    f.steer(Pad(), 0.11);
    assert not f.is_guarded();
    assert f.is_shown();
}

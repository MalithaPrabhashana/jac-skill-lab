test "a held key speeds the fish up a little each frame" {
    f = Fish();
    f.step(1.0, 0.0, 0.1);
    first = f.vx;
    f.step(1.0, 0.0, 0.1);
    assert first > 0.0 and f.vx > first;
}

test "letting go slows the fish" {
    f = Fish(vx=200.0);
    f.step(0.0, 0.0, 0.1);
    assert f.vx < 200.0 and f.vx > 0.0;
}

test "the fish never goes faster than the top speed" {
    f = Fish();
    for i in range(200) {
        f.step(1.0, 1.0, 0.1);
    }
    speed = sqrt(f.vx * f.vx + f.vy * f.vy);
    assert speed <= TOP_SPEED + 0.001;
}

test "the fish stays inside the pool" {
    f = Fish(x=900.0, y=600.0, vx=0.0);
    for i in range(300) {
        f.step(1.0, 1.0, 0.05);
    }
    assert f.x <= WIDTH - f.size and f.y <= HEIGHT - f.size;
}

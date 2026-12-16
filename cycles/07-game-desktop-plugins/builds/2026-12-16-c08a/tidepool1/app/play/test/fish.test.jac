glob FRAME: float = 1.0 / 60.0;

def hold(fish: Fish, pad: Pad, frames: int) {
    for _ in range(frames) {
        fish.steer(pad, FRAME);
    }
}

test "holding a key speeds the fish up a little at a time" {
    f = Fish(x=20.0);
    hold(f, Pad(right=True), 1);
    first = f.vx;
    assert 0.0 < first and first < MAX_SPEED / 10.0;
    hold(f, Pad(right=True), 10);
    assert f.vx > first;
    hold(f, Pad(right=True), 60);
    assert abs(f.vx - MAX_SPEED) < 0.001;
}

test "letting go slows the fish to a stop" {
    f = Fish(x=200.0);
    hold(f, Pad(right=True), 30);
    moving = f.vx;
    hold(f, Pad(), 10);
    assert 0.0 < f.vx and f.vx < moving;
    hold(f, Pad(), 240);
    assert f.vx < 1.0;
}

test "each direction moves the fish its way, WASD and arrows alike" {
    for (pad, dx, dy) in [
        (Pad(left=True), -1.0, 0.0),
        (Pad(right=True), 1.0, 0.0),
        (Pad(up=True), 0.0, -1.0),
        (Pad(down=True), 0.0, 1.0),
    ] {
        f = Fish();
        (x0, y0) = (f.x, f.y);
        hold(f, pad, 20);
        assert (f.x - x0) * dx >= 0.0 and (f.y - y0) * dy >= 0.0;
        assert abs(f.x - x0) + abs(f.y - y0) > 5.0;
    }
}

test "diagonal swimming is no faster than straight" {
    f = Fish();
    hold(f, Pad(right=True, down=True), 200);
    assert f.speed() <= MAX_SPEED + 0.001;
}

test "the fish faces the way it swims" {
    f = Fish();
    hold(f, Pad(left=True), 10);
    assert f.facing == -1.0;
    hold(f, Pad(right=True), 40);
    assert f.facing == 1.0;
}

test "the walls keep the fish in the pool" {
    f = Fish();
    hold(f, Pad(left=True, up=True), 600);
    assert f.x >= f.size and f.y >= TOP;
    hold(f, Pad(right=True, down=True), 600);
    assert f.x <= POOL_W - f.size and f.y <= POOL_H;
}

test "touching is measured from centre to centre against both sizes" {
    f = Fish(x=100.0, y=100.0, size=10.0);
    assert f.touches(114.0, 100.0, 5.0);
    assert not f.touches(116.0, 100.0, 5.0);
}

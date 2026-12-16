def held(pad: Pad, frames: int) -> Fish {
    fish = Fish();
    for _ in range(frames) {
        fish.steer(pad, 1.0 / 60.0);
    }
    return fish;
}

test "a held key speeds the fish up a little each frame" {
    fish = Fish();
    pad = Pad(right=True);
    speeds: list[float] = [];
    for _ in range(10) {
        fish.steer(pad, 1.0 / 60.0);
        speeds.append(fish.vx);
    }
    for i in range(1, len(speeds)) {
        assert speeds[i] > speeds[i - 1];
    }
    assert speeds[0] < fish.top_speed() / 4.0;
    assert fish.x > 480.0;
}

test "the fish never swims faster than its top speed, even on a diagonal" {
    fish = held(Pad(right=True, down=True), 120);
    speed = (fish.vx * fish.vx + fish.vy * fish.vy) ** 0.5;
    assert speed <= fish.top_speed() + 0.001;
    assert speed > fish.top_speed() * 0.99;
}

test "letting go slows the fish to a stop" {
    fish = held(Pad(left=True), 30);
    assert fish.vx < 0.0;
    before = fish.vx;
    fish.steer(Pad(), 1.0 / 60.0);
    assert before < fish.vx < 0.0;
    for _ in range(60) {
        fish.steer(Pad(), 1.0 / 60.0);
    }
    assert fish.vx == 0.0 and fish.vy == 0.0;
}

test "the fish turns to face the way it swims" {
    assert held(Pad(left=True), 2).facing == -1.0;
    assert held(Pad(right=True), 2).facing == 1.0;
    assert held(Pad(up=True), 2).facing == 1.0;
}

test "the walls, the surface and the sand keep the fish in the pool" {
    for pad in [Pad(left=True, up=True), Pad(right=True, down=True)] {
        fish = held(pad, 600);
        assert fish.size * 1.8 <= fish.x <= POOL_W - fish.size * 1.8;
        assert SURFACE + fish.size <= fish.y <= FLOOR - fish.size;
    }
}

test "a bigger fish is a little slower" {
    small = Fish();
    big = Fish(size=30.0);
    assert big.top_speed() < small.top_speed();
}

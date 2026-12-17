test "holding right speeds the fish up and moves it right" {
    fish = Fish();
    held = Pad(right=True);
    start = fish.x;
    for i = 0 while i < 60 with i += 1 {
        fish.steer(held, 1.0 / 60.0);
    }
    assert fish.x > start;
    assert fish.vx == MAX_SPEED;
    assert fish.facing == 1.0;
}

test "letting go slows the fish down" {
    fish = Fish(vx=MAX_SPEED);
    for i = 0 while i < 120 with i += 1 {
        fish.steer(Pad(), 1.0 / 60.0);
    }
    assert fish.vx == 0.0;
}

test "the fish stops at the walls of the pool" {
    fish = Fish(x=POOL_W - 100.0, y=POOL_H / 2.0);
    for i = 0 while i < 600 with i += 1 {
        fish.steer(Pad(right=True, down=True), 1.0 / 60.0);
    }
    assert fish.x == POOL_W - fish.size;
    assert fish.y == POOL_H - fish.size;
}

test "diagonal keys do not outrun straight ones" {
    fish = Fish();
    for i = 0 while i < 120 with i += 1 {
        fish.steer(Pad(left=True, up=True), 1.0 / 60.0);
    }
    assert fish.vx < -MAX_SPEED * 0.7 and fish.vx > -MAX_SPEED * 0.72;
}

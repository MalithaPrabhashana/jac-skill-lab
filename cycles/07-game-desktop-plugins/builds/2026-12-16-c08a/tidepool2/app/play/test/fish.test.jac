test "a pressed key starts the fish at its base speed" {
    fish = Fish(x=100.0, y=100.0);
    fish.steer(1.0, 0.0, 0.01);
    assert BASE_SPEED <= fish.vx < BASE_SPEED + 10.0, f"vx {fish.vx}";
    assert fish.x > 100.0;
}

test "holding a key speeds the fish up, to a limit" {
    fish = Fish(x=100.0, y=100.0);
    for _ in range(12) {
        fish.steer(1.0, 0.0, 0.01);
    }
    early = fish.vx;
    for _ in range(50) {
        fish.steer(1.0, 0.0, 0.01);
    }
    assert fish.vx > early, f"{fish.vx} after {early}";
    for _ in range(500) {
        fish.steer(1.0, 0.0, 0.01);
    }
    assert fish.vx == MAX_SPEED;
}

test "letting go slows the fish until it stops" {
    fish = Fish(x=100.0, y=100.0, vx=-MAX_SPEED, vy=MAX_SPEED);
    fish.steer(0.0, 0.0, 0.1);
    assert -MAX_SPEED < fish.vx < 0.0;
    assert 0.0 < fish.vy < MAX_SPEED;
    for _ in range(200) {
        fish.steer(0.0, 0.0, 0.01);
    }
    assert fish.vx == 0.0 and fish.vy == 0.0;
}

test "the fish faces the way it last swam" {
    fish = Fish(x=100.0, y=100.0);
    assert fish.facing == 1.0;
    fish.steer(-1.0, 0.0, 0.01);
    assert fish.facing == -1.0;
    fish.steer(0.0, 1.0, 0.01);
    assert fish.facing == -1.0;
}

test "the fish stays inside the pool" {
    fish = Fish(x=-50.0, y=900.0, vx=-100.0, vy=100.0, radius=10.0);
    fish.keep_inside(0.0, 40.0, 960.0, 600.0);
    assert fish.x == 10.0 and fish.y == 590.0;
    assert fish.vx == 0.0 and fish.vy == 0.0;
    fish = Fish(x=2000.0, y=0.0, radius=10.0);
    fish.keep_inside(0.0, 40.0, 960.0, 600.0);
    assert fish.x == 950.0 and fish.y == 50.0;
}

test "growing makes the fish bigger" {
    fish = Fish(x=0.0, y=0.0, radius=START_RADIUS);
    fish.grow(1.5);
    assert fish.radius == START_RADIUS + 1.5;
}

test "a guarded fish cannot be hurt, blinks, and its guard runs out" {
    fish = Fish(x=100.0, y=100.0);
    assert fish.can_be_hurt() and fish.shown();
    fish.guard = 2.0;
    assert not fish.can_be_hurt();
    seen = set[bool]();
    for _ in range(40) {
        fish.steer(0.0, 0.0, 0.025);
        seen.add(fish.shown());
    }
    assert seen == {True, False}, "it blinks";
    assert not fish.can_be_hurt();
    for _ in range(50) {
        fish.steer(0.0, 0.0, 0.025);
    }
    assert fish.can_be_hurt() and fish.shown();
}

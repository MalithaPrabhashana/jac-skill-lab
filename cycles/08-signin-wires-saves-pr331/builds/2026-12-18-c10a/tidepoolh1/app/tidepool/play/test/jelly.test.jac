test "a jellyfish drifts across the pool" {
    j = Jelly(x=100.0, y=300.0, base_y=300.0, speed=50.0);
    j.move(1.0);
    assert j.x == 150.0;
}

test "a jellyfish swims in a wavy line, not a straight one" {
    j = Jelly(x=100.0, y=300.0, base_y=300.0, speed=0.0, phase=0.0);
    seen: list[float] = [];
    for i in range(30) {
        j.move(0.1);
        seen.append(j.y);
    }
    assert max(seen) > 300.0 + WAVE_HEIGHT * 0.5;
    assert min(seen) < 300.0 - WAVE_HEIGHT * 0.5;
}

test "a jellyfish that leaves one side comes back in on the other" {
    right = Jelly(x=WIDTH + 20.0, y=300.0, base_y=300.0, speed=40.0);
    right.move(0.01);
    assert right.x < 0.0;
    left = Jelly(x=-40.0, y=300.0, base_y=300.0, speed=-40.0);
    left.move(0.01);
    assert left.x > WIDTH;
}

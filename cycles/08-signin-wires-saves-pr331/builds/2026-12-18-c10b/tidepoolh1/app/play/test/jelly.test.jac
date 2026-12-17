test "a jellyfish drifts along its speed" {
    j = Jelly(x=100.0, base=300.0, speed=50.0);
    j.step(0.1);
    assert abs(j.x - 105.0) < 0.001;
}

test "a jellyfish that leaves one side comes back on the other" {
    j = Jelly(x=-200.0, base=300.0, speed=-10.0);
    j.step(0.0);
    assert j.x > POOL_W;
}

test "a jellyfish swims in a wave around its base line" {
    j = Jelly(x=100.0, base=300.0, speed=0.0, phase=0.0);
    assert abs(j.y() - 300.0) < 0.001;
    j.phase = 1.5707963;
    assert abs(j.y() - 340.0) < 0.01;
}

test "make_jellies makes the number asked for, inside the pool" {
    jellies = make_jellies(4, 60.0);
    assert len(jellies) == 4;
    for j in jellies {
        assert abs(abs(j.speed) - 60.0) < 0.001;
        assert j.x >= 0.0 and j.x <= POOL_W;
        assert j.base >= 140.0 and j.base <= 520.0;
    }
}

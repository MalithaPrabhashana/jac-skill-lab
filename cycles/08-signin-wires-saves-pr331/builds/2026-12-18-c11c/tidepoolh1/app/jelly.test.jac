test "a jellyfish drifts sideways in a wavy line" {
    rng = Rng();
    jelly = Jelly(x=100.0, lane=300.0, phase=0.0, speed=60.0);
    jelly.advance(0.5, rng);
    assert jelly.x == 130.0;
    assert jelly.y != 300.0;
    assert abs(jelly.y - 300.0) <= WAVE_HEIGHT;
}

test "a jellyfish that leaves the pool comes back at the far side" {
    rng = Rng();
    jelly = Jelly(x=POOL_W + 40.0, lane=300.0, phase=0.0, speed=60.0);
    jelly.advance(0.01, rng);
    assert jelly.x < 0.0;
    lone = Jelly(x=-40.0, lane=300.0, phase=0.0, speed=-60.0);
    lone.advance(0.01, rng);
    assert lone.x > POOL_W;
}

test "spawned jellyfish start inside the pool's lanes" {
    rng = Rng();
    for i = 0 while i < 50 with i += 1 {
        j = spawn_jelly(rng, 80.0);
        assert j.lane >= LANE_TOP and j.lane <= LANE_BOTTOM;
        assert j.speed == 80.0 or j.speed == -80.0;
    }
}

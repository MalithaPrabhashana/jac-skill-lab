test "a jellyfish moves across in its heading" {
    j = Jelly(x=100.0, base_y=300.0, heading=1.0, speed=50.0);
    j.drift(1.0);
    assert j.x == 150.0;
    k = Jelly(x=100.0, base_y=300.0, heading=-1.0, speed=50.0);
    k.drift(1.0);
    assert k.x == 50.0;
}

test "a jellyfish bobs up and down in a wave as it goes" {
    j = Jelly(x=0.0, base_y=300.0, heading=1.0, speed=50.0, amp=40.0, freq=2.0);
    ys = [];
    for _ in range(100) {
        j.drift(0.05);
        ys.append(j.y());
    }
    assert min(ys) < 270.0 and max(ys) > 330.0;
    assert min(ys) >= 260.0 - 0.001 and max(ys) <= 340.0 + 0.001;
}

test "a jellyfish is past once it leaves the side it swims to" {
    j = Jelly(x=POOL_W + OFFSTAGE - 1.0, base_y=300.0, heading=1.0, speed=10.0);
    assert not j.is_past();
    j.drift(1.0);
    assert j.is_past();
    k = Jelly(x=-OFFSTAGE + 1.0, base_y=300.0, heading=-1.0, speed=10.0);
    k.drift(1.0);
    assert k.is_past();
}

test "a jellyfish stings a fish at its tentacles and misses one far off" {
    j = Jelly(x=400.0, base_y=300.0, heading=1.0, speed=0.0, amp=0.0);
    assert j.touches(Fish(x=400.0, y=300.0 + j.radius));
    assert not j.touches(Fish(x=400.0, y=420.0));
    assert not j.touches(Fish(x=520.0, y=300.0));
}

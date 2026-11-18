import from transit { Stop, connect, reachable, max_zone, travel_time }

test "sanity checks" {
    a = Stop(name="A", zone=1);
    b = Stop(name="B", zone=5);
    c = Stop(name="C", zone=2);

    connect(a, b, 3);
    connect(b, c, 4);
    connect(c, a, 1);

    assert reachable(a) == ["B", "C"];
    assert max_zone(a) == 5;
    assert travel_time([a, b, c]) == 7;
    assert travel_time([a]) == 0;
    assert travel_time([]) == 0;

    err = None;
    try {
        travel_time([a, c]);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

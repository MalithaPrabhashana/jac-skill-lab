import from transit { Stop, connect, reachable, max_zone, travel_time }

test "cycle back to start is excluded" {
    b = Stop(name="B", zone=1);
    c = Stop(name="C", zone=2);
    d = Stop(name="D", zone=2);
    connect(b, c, 4);
    connect(c, d, 6);
    connect(d, b, 3);
    assert reachable(b) == ["C", "D"];
    assert max_zone(b) == 2;
}

test "travel time raises on missing link" {
    x = Stop(name="X", zone=1);
    y = Stop(name="Y", zone=1);
    err = None;
    try {
        travel_time([x, y]);
    } except ValueError as e {
        err = e;
    }
    assert err is not None;
}

test "travel time of empty and single-stop path is zero" {
    x = Stop(name="X2", zone=1);
    assert travel_time([]) == 0;
    assert travel_time([x]) == 0;
}

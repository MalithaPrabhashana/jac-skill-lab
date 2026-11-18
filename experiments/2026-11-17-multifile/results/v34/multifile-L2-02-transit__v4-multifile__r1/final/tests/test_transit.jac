import from transit { Stop, connect, reachable, max_zone, travel_time }

test "reachable excludes start and handles cycles" {
    a = Stop(name="A", zone=1);
    b = Stop(name="B", zone=2);
    c = Stop(name="C", zone=5);
    connect(a, b, 1);
    connect(b, c, 1);
    connect(c, a, 1);
    assert reachable(a) == ["B", "C"];
    assert max_zone(a) == 5;
}

test "travel_time sums minutes and errors on missing link" {
    a = Stop(name="A", zone=1);
    b = Stop(name="B", zone=1);
    c = Stop(name="C", zone=1);
    connect(a, b, 3);
    connect(b, c, 4);
    assert travel_time([a, b, c]) == 7;
    assert travel_time([a]) == 0;
    assert travel_time([]) == 0;
    raised = False;
    try {
        travel_time([a, c]);
    } except ValueError {
        raised = True;
    }
    assert raised;
}

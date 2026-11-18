import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    a = Stop(name="A", zone=1);
    b = Stop(name="B", zone=1);
    c = Stop(name="C", zone=2);
    d = Stop(name="D", zone=2);
    e = Stop(name="E", zone=3);

    connect(a, b, 5);
    connect(b, c, 4);
    connect(c, d, 6);
    connect(d, a, 3);
    connect(d, e, 2);

    print("Reachable from A:", reachable(a));
    print("Max zone from A:", max_zone(a));
    print("Travel time A->B->C->D:", travel_time([a, b, c, d]));
}

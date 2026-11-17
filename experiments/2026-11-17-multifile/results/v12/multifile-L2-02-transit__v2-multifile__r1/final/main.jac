import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    a = Stop(name="Alpha", zone=1);
    b = Stop(name="Bravo", zone=1);
    c = Stop(name="Charlie", zone=2);
    d = Stop(name="Delta", zone=2);
    e = Stop(name="Echo", zone=3);

    connect(a, b, 5);
    connect(b, c, 7);
    connect(c, d, 4);
    connect(d, e, 6);
    connect(e, a, 10);

    print(reachable(a));
    print(max_zone(a));
    print(travel_time([a, b, c, d]));
}

import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    a = Stop(name="Alpha", zone=1);
    b = Stop(name="Beta", zone=2);
    c = Stop(name="Gamma", zone=1);
    d = Stop(name="Delta", zone=3);
    e = Stop(name="Epsilon", zone=2);

    connect(a, b, 5);
    connect(b, c, 3);
    connect(c, d, 4);
    connect(d, e, 2);
    connect(e, a, 6);
    connect(b, e, 10);

    print(reachable(a));
    print(max_zone(a));
    print(travel_time([a, b, c, d]));
}

import from transit { Stop, connect, reachable, travel_time }

with entry:__main__ {
    a = Stop(name="Alpha", zone=1);
    b = Stop(name="Beta", zone=1);
    c = Stop(name="Gamma", zone=2);
    d = Stop(name="Delta", zone=2);
    e = Stop(name="Epsilon", zone=3);

    connect(a, b, 5);
    connect(b, c, 7);
    connect(c, d, 3);
    connect(d, a, 10);
    connect(d, e, 4);

    print(reachable(a));
    print(travel_time([a, b, c, d, e]));
}

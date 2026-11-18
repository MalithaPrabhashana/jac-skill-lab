import from transit { Stop, connect, reachable, travel_time }

with entry:__main__ {
    a = Stop(name="Alpha", zone=1);
    b = Stop(name="Bravo", zone=1);
    c = Stop(name="Charlie", zone=2);
    d = Stop(name="Delta", zone=3);
    e = Stop(name="Echo", zone=2);
    connect(a, b, 4);
    connect(b, c, 6);
    connect(c, a, 5);
    connect(c, d, 7);
    connect(e, a, 3);
    print(f"from Alpha: {reachable(a)}");
    print(f"Alpha to Delta: {travel_time([a, b, c, d])} minutes");
}

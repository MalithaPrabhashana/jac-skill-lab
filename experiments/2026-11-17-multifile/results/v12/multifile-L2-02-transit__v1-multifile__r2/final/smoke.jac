import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    a = Stop(name="A", zone=1);
    b = Stop(name="B", zone=5);
    c = Stop(name="C", zone=2);
    connect(a, b, 2);
    connect(b, a, 3);

    print(max_zone(a));
    print(reachable(b));

    try {
        travel_time([a, c]);
        print("no error raised - BUG");
    } except ValueError as e {
        print("ValueError raised correctly");
    }
}

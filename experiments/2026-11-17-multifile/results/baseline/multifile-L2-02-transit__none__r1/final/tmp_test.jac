import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    a = Stop(name="A", zone=1);
    b = Stop(name="B", zone=5);
    c = Stop(name="C", zone=2);
    root ++> a;
    root ++> b;
    root ++> c;
    connect(a, b, 10);

    print(travel_time([]));
    print(travel_time([a]));
    print(travel_time([a, b]));

    print(reachable(a));
    print(max_zone(a));

    try {
        travel_time([a, c]);
        print("ERROR: should have raised");
    } except ValueError as e {
        print("correctly raised:", e);
    }
}

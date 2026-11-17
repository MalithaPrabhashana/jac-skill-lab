import from transit { Stop, connect, reachable, travel_time }

with entry:__main__ {
    downtown = Stop(name="Downtown", zone=1);
    midtown = Stop(name="Midtown", zone=1);
    uptown = Stop(name="Uptown", zone=2);
    airport = Stop(name="Airport", zone=3);
    harbor = Stop(name="Harbor", zone=2);

    connect(downtown, midtown, 4);
    connect(midtown, uptown, 6);
    connect(uptown, downtown, 5);
    connect(midtown, airport, 20);
    connect(airport, harbor, 8);

    print(reachable(downtown));
    print(travel_time([downtown, midtown, airport, harbor]));
}

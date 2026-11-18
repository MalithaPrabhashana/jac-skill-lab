import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    central = Stop(name="Central", zone=1);
    north = Stop(name="North", zone=1);
    east = Stop(name="East", zone=2);
    south = Stop(name="South", zone=2);
    west = Stop(name="West", zone=3);

    connect(central, north, 4);
    connect(north, east, 6);
    connect(east, south, 3);
    connect(south, central, 5);  # cycle back to Central
    connect(central, west, 10);

    print(f"Reachable from Central: {reachable(central)}");
    print(f"Max zone from Central: {max_zone(central)}");

    path = [central, north, east, south];
    print(f"Travel time Central->North->East->South: {travel_time(path)} minutes");
}

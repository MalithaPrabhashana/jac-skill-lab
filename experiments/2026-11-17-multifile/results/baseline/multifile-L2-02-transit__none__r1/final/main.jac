import from transit { Stop, connect, reachable, max_zone, travel_time }

with entry:__main__ {
    central = Stop(name="Central", zone=1);
    north = Stop(name="North", zone=2);
    east = Stop(name="East", zone=2);
    south = Stop(name="South", zone=3);
    west = Stop(name="West", zone=1);

    root ++> central;
    root ++> north;
    root ++> east;
    root ++> south;
    root ++> west;

    connect(central, north, 5);
    connect(north, east, 4);
    connect(east, south, 6);
    connect(south, central, 7);
    connect(central, west, 3);

    print("Reachable from Central:", reachable(central));
    print("Max zone from Central:", max_zone(central));
    print("Travel time Central -> North -> East:", travel_time([central, north, east]));
}

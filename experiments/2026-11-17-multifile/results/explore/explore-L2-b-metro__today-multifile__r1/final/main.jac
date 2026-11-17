import from graph.stations { Station }
import from graph.lines { Track }
import from walkers.explore { Explore }

with entry:__main__ {
    central = Station(name="Central", zone=1);
    north = Station(name="North", zone=1);
    east = Station(name="East", zone=2);
    south = Station(name="South", zone=2);
    west = Station(name="West", zone=1);
    airport = Station(name="Airport", zone=3);

    central +>:Track(minutes=3):+> north;
    north +>:Track(minutes=4):+> east;
    east +>:Track(minutes=5):+> south;
    south +>:Track(minutes=4):+> west;
    west +>:Track(minutes=3):+> central;
    south +>:Track(minutes=10):+> airport;

    result = Explore() spawn central;

    print(f"Stations reached from {central.name}:");
    for station in result.found {
        print(f"  {station.name} (zone {station.zone})");
    }
    print(f"Total stations found: {len(result.found)}");
}

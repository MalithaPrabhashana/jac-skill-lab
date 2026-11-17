import from graph.stations { Station }
import from graph.lines { Track }
import from walkers.explore { Explore }

with entry {
    central = Station(name="Central", zone=1);
    north = Station(name="North", zone=1);
    east = Station(name="East", zone=2);
    south = Station(name="South", zone=2);
    west = Station(name="West", zone=3);
    airport = Station(name="Airport", zone=3);

    central +>:Track(minutes=4):+> north;
    north +>:Track(minutes=6):+> east;
    east +>:Track(minutes=5):+> south;
    south +>:Track(minutes=7):+> west;
    west +>:Track(minutes=3):+> central;
    west +>:Track(minutes=9):+> airport;

    explorer = central spawn Explore();

    print(f"Reached {len(explorer.found)} stations:");
    for station in explorer.found {
        print(f"  {station.name} (zone {station.zone})");
    }
}

import from graph.stations { Station }
import from graph.lines { Track }

walker Explore {
    has found: list[Station] = [];

    can start with Station entry {
        if here in self.found {
            skip;
        }
        self.found.append(here);
        visit [-->];
    }
}

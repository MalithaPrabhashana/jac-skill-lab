import from graph.stations { Station }

walker Explore {
    has found: list[Station] = [];

    can explore with Station entry {
        if here in self.found {
            skip;
        }
        self.found.append(here);
        visit [-->];
    }
}

import from graph.stations { Station }

edge Track: Station --> Station {
    has minutes: int;
}

import from transit.stops { Stop }

edge Link: Stop --> Stop {
    has minutes: int;
}

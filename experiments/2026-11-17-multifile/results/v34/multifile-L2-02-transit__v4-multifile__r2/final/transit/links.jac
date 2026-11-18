import from .stops { Stop }

edge Link: Stop --> Stop {
    has minutes: int;
}

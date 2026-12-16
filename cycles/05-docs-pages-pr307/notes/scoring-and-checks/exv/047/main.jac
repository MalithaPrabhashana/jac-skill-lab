# expect: E0109 x2
import from jaclang.comptime { fields, members }

comptime def small(t: any) {
    comptime assert len(fields(t)) <= 2, "a small class has 2 fields at most";
}

comptime def paired(e: any) {
    comptime assert len(members(e)) == 2, "an enum of two members";
}

@small
obj Pixel {
    has r: int = 0,
        g: int = 0,
        b: int = 0;
}

@paired
enum Signal {
    STOP,
    WAIT,
    GO,
}

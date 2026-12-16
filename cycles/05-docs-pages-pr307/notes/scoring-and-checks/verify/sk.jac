import from jaclang.comptime { reads }

node N {
    has v: int = 0;
}

walker Count {
    has n: int = 0;

    can go with N entry {
        self.n += 1;
    }
}

"""Counts by a walker."""
@reads
def count(n: N) -> int {
    w = n spawn Count();
    return w.n;
}


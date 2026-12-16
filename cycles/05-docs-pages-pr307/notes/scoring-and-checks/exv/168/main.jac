# expect: E2086, E2018
edge Road {
    has km: int = 0;
}

walker Tour {
    can start with `root entry {
        visit [-->];
    }
}

with entry {
    root spawn Tour();
}

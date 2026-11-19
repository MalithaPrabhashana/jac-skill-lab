"""counter - Server-Side Data Layer.

The count is kept as a single `Counter` node attached to the shared `root`,
so it persists across page reloads and server restarts.

The walkers are `:pub`, so they need no login: `root` is the shared global
graph and every visitor sees the same count.
"""

node Counter {
    has count: int = 0;
}

walker:pub GetCount {
    """Report the counter, creating it on first visit."""
    has reports: list[Counter] = [];

    can get with Root entry {
        counters = [-->[?:Counter]];
        if counters {
            report counters[0];
        } else {
            report here ++> Counter();
        }
    }
}

walker:pub Increment {
    """Increase the counter by one and report the new value."""
    has reports: list[Counter] = [];

    can bump with Root entry {
        counters = [-->[?:Counter]];
        if counters {
            counter = counters[0];
        } else {
            counter = here ++> Counter();
        }
        counter.count += 1;
        report counter;
    }
}

walker:pub Reset {
    """Set the counter back to zero and report it."""
    has reports: list[Counter] = [];

    can reset with Root entry {
        counters = [-->[?:Counter]];
        if counters {
            counter = counters[0];
        } else {
            counter = here ++> Counter();
        }
        counter.count = 0;
        report counter;
    }
}

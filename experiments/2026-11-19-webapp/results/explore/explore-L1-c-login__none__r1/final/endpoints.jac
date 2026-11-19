"""login - Server-Side Data Layer.

Each user's visit count lives as a single `Counter` node attached to their
own root. The walkers below are `:protect`, so a caller must be logged in;
Jac then binds `root` to that caller's own isolated root, which is what
keeps one user's count separate from another's.
"""

node Counter {
    has count: int = 0;
}

walker:protect GetVisits {
    """Report the current user's visit counter (nothing if they have none yet)."""
    has reports: list[Counter] = [];

    can collect with Root entry {
        visit [-->];
    }

    can gather with Counter entry {
        report here;
    }
}

walker:protect IncrementVisits {
    """Increment the current user's visit counter and report the new total."""
    has reports: list[Counter] = [];

    can bump with Root entry {
        visit [-->] else {
            new_counter = here ++> Counter(count=1);
            report new_counter;
            disengage;
        }
    }

    can increment with Counter entry {
        here.count += 1;
        report here;
    }
}
